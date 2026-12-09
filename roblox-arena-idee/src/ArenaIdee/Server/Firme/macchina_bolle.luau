-- MACCHINA DELLE BOLLE (stella N, build): la macchina si pianta e riempie l'arena di bolle che fanno
-- rimbalzare, come sempre. In piu' sputa uno sciame di bolline che vola sopra il nemico e si mette in fila
-- a formare una parola: "P O P". Poi le lettere cadono una alla volta (cerchio sotto ognuna) e gli
-- scoppiano in testa: "P!", "O!"... e l'ultima "P!" lo fa rimbalzare in alto come una pallina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 150, 210)
	local AZURE = Color3.fromRGB(140, 210, 255)
	-- lettere 3x4 (righe dall'alto)
	local FONT = {
		P = { "###", "#.#", "###", "#.." },
		O = { "###", "#.#", "#.#", "###" },
	}
	local WORD = { "P", "O", "P" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local c1 = item.colors[1] or PINK
			local c2 = item.colors[2] or AZURE
			local c = G.fxColor(item.fx, c2)
			local side = Vector3.new(-dir.Z, 0, dir.X)
			local src = S.ground(spot) + UP * 3
			local e
			local letters = {}
			local st = { P = nil, drop = {}, t = 0 }
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				e = S.enemy(u, 55)
				st.P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				S.say(src, "BLUB BLUB...", c1, 0.6)
				local n = 0
				for li = 1, 3 do
					local g = FONT[WORD[li]]
					letters[li] = { balls = {}, offs = {} }
					for r = 1, 4 do
						for col = 1, 3 do
							if string.sub(g[r], col, col) == "#" then
								n = n + 1
								local b = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = (n % 2 == 0) and c1 or c2, mat = "Glass", transp = 0.45, life = 3.6, cf = CFrame.new(src) })
								local off = side * ((li - 2) * 3.6 + (col - 2) * 0.95) + UP * ((4 - r) * 0.95)
								local L = letters[li]
								L.balls[#L.balls + 1] = b
								L.offs[#L.offs + 1] = off
							end
						end
					end
				end
			end, "bolle sciame")
			-- le bolline volano al loro posto e ondeggiano; le lettere cadono quando tocca a loro
			S.loop(function(dt, t)
				if not st.P then
					return S.alive(rec)
				end
				st.t = st.t + dt
				for li = 1, #letters do
					local L = letters[li]
					local drop = st.drop[li]
					for j = 1, #L.balls do
						local b = L.balls[j]
						if b.Parent then
							local home = st.P + UP * 7 + L.offs[j] + UP * math.sin(t * 3 + j) * 0.15
							local a = math.clamp((st.t - j * 0.03 - li * 0.1) / 0.5, 0, 1)
							local p = src:Lerp(home, S.ease.out(a))
							if drop then
								local f = drop.f
								local tgt = drop.T + UP * 3 + (L.offs[j] - side * (li - 2) * 3.6) * (1 - f * 0.6)
								p = home:Lerp(tgt, f * f)
							end
							b.CFrame = CFrame.new(p)
						end
					end
				end
				return S.alive(rec)
			end, 3.8)
			-- le tre lettere cadono una alla volta
			for li = 1, 3 do
				local T
				G.after(1.0 + (li - 1) * 0.6, function()
					if not (S.alive(rec) and u.alive and st.P) then
						return
					end
					T = S.ground(e and e.alive and G.pos(e) or st.P)
					S.warn(T, 3, 0.55, (li == 2) and c2 or c1)
					if li == 1 then
						S.say(st.P + UP * 11, "LEGGI QUI!", c1, 0.7)
					end
				end, "bolle avviso")
				G.after(1.55 + (li - 1) * 0.6, function()
					if not (S.alive(rec) and u.alive and T) then
						return
					end
					local d = { T = T, f = 0 }
					st.drop[li] = d
					S.anim(0.15, function(a)
						d.f = a
					end, function()
						local L = letters[li]
						for j = 1, #L.balls do
							S.remove(L.balls[j])
						end
						local last = li == 3
						S.show("label", T + UP * 5, { tx = WORD[li] .. "!", c = (li == 2) and c2 or c1, size = last and 1.5 or 1 })
						S.show("props", T + UP * 3, { mode = "ball", c = c1, c2 = c2, n = 8, size = 0.4 })
						S.fx("pop", { c = c, pos = T + UP * 3, r = 3 })
						S.hit(u, T, 3, (last and 7 or 3) * k, { knock = last and 8 or 4, up = last and 45 or nil, fx = item.fx, bag = rec })
						if last then
							S.show("confetti", T + UP * 4, { c = c1, c2 = c2, n = 14 })
						end
					end)
				end, "bolle caduta")
			end
		end,
	}
end
