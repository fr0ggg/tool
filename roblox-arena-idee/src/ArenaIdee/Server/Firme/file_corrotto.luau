-- FILE CORROTTO (stella O, bomb): il file che esplode in pixel velenosi resta. In piu' sopra il nemico si apre
-- una PAGINA gigante fatta di nove tessere: "APERTURA FILE...". Le tessere si scambiano di posto come un
-- puzzle impazzito ("%#@?!") e si colorano di verde e magenta, poi una dopo l'altra piombano a terra a
-- scacchiera attorno a lui, ognuna con la sua ombra d'avviso. L'ultima, quella col punto esclamativo, si
-- gonfia e gli casca dritta in testa: "IMPOSSIBILE APRIRE IL FILE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(60, 255, 120)
	local MAGENTA = Color3.fromRGB(240, 60, 220)
	local PAPER = Color3.fromRGB(245, 245, 240)
	local GAP = 2.7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cG = item.colors[1] or GREEN
			local cM = item.colors[2] or MAGENTA
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.7
				local C = P + UP * 10
				local face = CFrame.lookAt(C, C - d)
				local rot = face - face.Position
				-- tessere: slot nella pagina, casella a terra, e chi cade (fall = { t0, durata })
				local tiles, slot, ground = {}, {}, {}
				local center = 5
				for i = 1, 9 do
					local gx, gy = (i - 1) % 3 - 1, math.floor((i - 1) / 3) - 1
					tiles[i] = S.part({ size = Vector3.new(2.5, 2.5, 0.3), color = PAPER, life = L })
					slot[i] = i
					ground[i] = P + side * gx * GAP - d * gy * GAP
				end
				local bar = S.part({ size = Vector3.new(0.45, 1.3, 0.2), color = Color3.fromRGB(20, 20, 20), life = L })
				local dot = S.part({ size = Vector3.new(0.45, 0.4, 0.2), color = Color3.fromRGB(20, 20, 20), life = L })
				local cur, fall = {}, {}
				local function slotCF(s)
					local gx, gy = (s - 1) % 3 - 1, math.floor((s - 1) / 3) - 1
					return face * CFrame.new(gx * GAP, -gy * GAP, 0)
				end
				for i = 1, 9 do
					cur[i] = slotCF(i)
				end
				local st = { big = 1, clock = 0 }
				S.loop(function(dt, t)
					if not tiles[1].Parent then
						return false
					end
					st.clock = t
					for i = 1, 9 do
						local f = fall[i]
						local cf
						if f and t >= f[1] then
							local a = math.min(1, (t - f[1]) / f[2])
							local to = CFrame.new(ground[i] + UP * 0.2) * rot * CFrame.Angles(-math.pi / 2, 0, 0)
							cf = f[3]:Lerp(to, a * a)
						elseif f then
							cf = f[3]
						else
							cur[i] = cur[i]:Lerp(slotCF(slot[i]), math.min(1, dt * 14))
							cf = cur[i]
						end
						local s = (i == center) and st.big or 1
						tiles[i].Size = Vector3.new(2.5 * s, 2.5 * s, 0.3)
						tiles[i].CFrame = cf
						if i == center then
							bar.CFrame = cf * CFrame.new(0, 0.35 * s, -0.2)
							dot.CFrame = cf * CFrame.new(0, -0.75 * s, -0.2)
						end
					end
					return S.alive(rec)
				end, L)
				S.say(C + UP * 5, "APERTURA FILE...", PAPER, 0.8)
				-- il puzzle impazzito: scambi di tessere
				for n = 1, 6 do
					G.after(0.2 + n * 0.17, function()
						local a, b = math.random(1, 9), math.random(1, 9)
						slot[a], slot[b] = slot[b], slot[a]
						for i = 1, 9 do
							if not fall[i] and i ~= center then
								tiles[i].Color = (math.random() < 0.5) and cG or cM
							end
						end
					end, "file scambio")
				end
				G.after(0.5, function()
					S.show("glyphs", C, { tx = "%#@?!", c = cM, mode = "burst", n = 6 })
				end, "file simboli")
				local function drop(i, dmg, r, label)
					fall[i] = { st.clock + 0.25, 0.3, cur[i] }
					G.after(0.55, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("props", ground[i] + UP * 0.5, { c = tiles[i].Color, n = 3, mode = "cube" })
						if label then
							S.show("label", ground[i] + UP * 6, { tx = label, c = cM, size = 1.1 })
							S.shake(ground[i], 0.5)
						end
						local _, list = S.hit(u, ground[i], r, dmg * k, { knock = 6, up = label and 8 or 0, fx = item.fx, bag = rec })
						if label then
							for j = 1, #list do
								S.status(list[j].u, "confuse", 1.2, 1, u)
							end
						end
					end, "file tessera")
				end
				local order = { { 1, 9 }, { 3, 7 }, { 2, 8 }, { 4, 6 } }
				for n = 1, 4 do
					G.after(1.3 + (n - 1) * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for j = 1, 2 do
							local i = order[n][j]
							S.warn(ground[i], 1.9, 0.55, c)
							drop(i, 3, 1.9, nil)
						end
					end, "file avviso")
				end
				S.seq({
					{ 2.4, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", C + UP * 4, { tx = "ERRORE DI LETTURA", c = cM, size = 0.9 })
						S.warn(P, 3.6, 0.8, c)
						S.anim(0.4, function(a)
							st.big = 1 + 0.8 * a
						end)
					end },
					{ 2.65, function()
						if S.alive(rec) then
							drop(center, 9, 3.6, "IMPOSSIBILE APRIRE IL FILE!")
						end
					end },
					{ 3.45, function()
						for i = 1, 9 do
							S.fade(tiles[i], 0.3)
						end
						S.fade(bar, 0.3)
						S.fade(dot, 0.3)
					end },
				})
			end, "file_corrotto")
		end,
	}
end
