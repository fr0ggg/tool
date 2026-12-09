-- BEAUTY CASE (stella S, trap): le chiazze di shampoo che fanno scivolare restano. In piu' accanto al nemico
-- atterra il beauty case, si apre con un "ZZZIP!" e ne saltano fuori tre FLACONCINI con le zampette: shampoo,
-- balsamo e bagnoschiuma. Gli ballano attorno in girotondo, "UN, DUE, TRE!", poi si fermano, si strizzano da
-- soli e gli tirano tre schizzi di schiuma (il cerchio avvisa): "SPLOTCH!". La schiuma sotto di lui cresce e
-- cresce in una COLONNA di bolle che lo solleva in alto, "SCHIUMA!", poi i flaconcini tornano a casa in fila
-- e il beauty case si richiude: "ZIP! TUTTO IN ORDINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CASE = Color3.fromRGB(250, 160, 200)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local BOT = { Color3.fromRGB(120, 200, 255), Color3.fromRGB(150, 230, 180), Color3.fromRGB(255, 200, 120) }
	local FOAM = Color3.fromRGB(235, 245, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cC = item.colors[1] or CASE
				local cW = item.colors[2] or WHITE
				local c = G.fxColor(item.fx, BOT[1])
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = Vector3.new(0, 0, -1)
				end
				local CB = CFrame.lookAt(P - d * 5 + UP * 1, P + UP * 1)
				local L = 3.5
				local box = S.part({ size = Vector3.new(4, 2, 2.6), color = cC, mat = "Fabric", life = L, cf = CB + UP * 10 })
				local lid = S.part({ size = Vector3.new(4, 0.4, 2.6), color = cW, mat = "Fabric", life = L })
				local bots, caps = {}, {}
				for i = 1, 3 do
					bots[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.9, 0.9), color = BOT[i], life = L })
					caps[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cW, life = L })
				end
				local column = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.5, 3.5), color = FOAM, mat = "Glass", transp = 1, life = L })
				-- y = caduta del beauty case, open = coperchio, mode: "in" dentro / "dance" girotondo / "squeeze" / "home"
				local st = { y = 10, open = 0, mode = "in", ang = 0, out = 0, squash = 1, col = 0 }
				local home = (CB * CFrame.new(0, 0.6, 0)).Position
				S.loop(function(dt, t)
					if not box.Parent then
						return false
					end
					box.CFrame = CB + UP * st.y
					lid.CFrame = CB * CFrame.new(0, 1 + st.y, 1.3) * CFrame.Angles(st.open * 1.8, 0, 0) * CFrame.new(0, 0.2, -1.3)
					st.ang = st.ang + dt * ((st.mode == "dance") and 4 or 0)
					for i = 1, 3 do
						local a = st.ang + i * math.pi * 2 / 3
						local ring = P + Vector3.new(math.cos(a), 0, math.sin(a)) * 3.3
						local hop = (st.mode == "dance") and math.abs(math.sin(t * 9 + i)) * 1.2 or 0
						local p = home:Lerp(ring, st.out) + UP * (0.8 + hop + math.sin(st.out * math.pi) * 3)
						local h = 1.6 * st.squash
						bots[i].Size = Vector3.new(h, 0.9 + (1 - st.squash) * 0.8, 0.9 + (1 - st.squash) * 0.8)
						bots[i].CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
						caps[i].CFrame = CFrame.new(p + UP * (h / 2 + 0.2))
					end
					if st.col > 0 then
						column.Transparency = 0.25
						column.Size = Vector3.new(7 * st.col, 3.5, 3.5)
						column.CFrame = CFrame.new(P + UP * (3.5 * st.col)) * CFrame.Angles(0, t * 2, math.pi / 2)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = 10 * (1 - a * a)
				end, function()
					S.fx("thud", { pos = P - d * 5, r = 2 })
					S.show("label", box.Position + UP * 3, { tx = "ZZZIP!", c = cC, size = 0.9 })
					S.anim(0.25, function(a)
						st.open = S.ease.back(a)
					end)
				end)
				S.seq({
					{ 0.5, function()
						st.mode = "dance"
						S.anim(0.4, function(a)
							st.out = a
						end)
						S.say(P + UP * 5, "UN, DUE, TRE!", BOT[2], 0.8)
						S.warn(P, 3.2, 0.9, c)
					end },
					{ 1.15, function()
						st.mode = "squeeze"
						S.anim(0.25, function(a)
							st.squash = 1 - 0.45 * a
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.squash = 1
						for i = 1, 3 do
							local blob = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = FOAM, life = 0.6, pos = bots[i].Position })
							S.fly(blob, bots[i].Position, P + UP * 1.5, 0.2, 2)
						end
						S.show("label", P + UP * 5, { tx = "SPLOTCH!", c = BOT[1], size = 1 })
						local _, list = S.hit(u, P, 3.2, 4 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1, 1, u)
						end
						S.warn(P, 3.6, 0.8, FOAM)
						S.anim(0.8, function(a)
							st.col = 0.15 + 0.25 * a
						end)
					end },
					{ 2.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.col = 0.4 + 0.6 * S.ease.out(a)
						end)
						S.show("label", P + UP * 9, { tx = "SCHIUMA!", c = FOAM, size = 1.3 })
						S.show("props", P + UP * 6, { c = FOAM, c2 = BOT[1], mode = "ball", n = 10, r = 3 })
						S.hit(u, P, 3.6, 7 * k, { knock = 6, up = 28, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						st.mode = "home"
						S.fade(column, 0.4)
						S.anim(0.45, function(a)
							st.out = 1 - a
						end, function()
							S.anim(0.2, function(a)
								st.open = 1 - a
							end)
							S.say(box, "ZIP! TUTTO IN ORDINE!", cC, 0.7)
						end)
					end },
					{ 3.3, function()
						S.fade(box, 0.2)
						S.fade(lid, 0.2)
						for i = 1, 3 do
							S.fade(bots[i], 0.2)
							S.fade(caps[i], 0.2)
						end
					end },
				})
			end, "beauty_case")
		end,
	}
end
