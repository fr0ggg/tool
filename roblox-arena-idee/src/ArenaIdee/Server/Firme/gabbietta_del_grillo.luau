-- GABBIETTA DEL GRILLO (stella N, build): la casetta col grillo che canta e fa dormire resta piantata, come
-- sempre. In piu' accanto al nemico compare una seconda casetta di legno con la porticina aperta: il grillo
-- esce sul suo balconcino, tutto contento, "BUONASERA A TUTTI!", e suona le sbarre come uno xilofono con la
-- zampa: "DIN! DON! DAN!", tre note volano sul nemico (il cerchio e' l'avviso). Per finire canta la NINNA
-- NANNA: una grossa nota morbida lo fa addormentare. Il grillo rientra, chiude la porta: "BUONANOTTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(170, 120, 70)
	local GOLD = Color3.fromRGB(240, 200, 80)
	local BUG = Color3.fromRGB(70, 60, 40)
	local NOTE = Color3.fromRGB(255, 235, 120)
	local NB = 6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, NOTE)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = P + side * 5 - d * 1
				local F = CFrame.lookAt(A, A + G.flatDir(A, O))
				local L = 3.9
				local parts = {}
				local function add(p)
					parts[#parts + 1] = p
					return p
				end
				add(S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = cW, mat = "Wood", life = L, cf = F * CFrame.new(0, 0.2, 0) * CFrame.Angles(0, 0, math.pi / 2) }))
				add(S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.2, 3.2), color = cW, mat = "Wood", life = L, cf = F * CFrame.new(0, 3.2, 0) * CFrame.Angles(0, 0, math.pi / 2) }))
				add(S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cW, mat = "Wood", life = L, cf = F * CFrame.new(0, 3.6, 0) }))
				add(S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = cG, mat = "Metal", life = L, cf = F * CFrame.new(0, 4.5, 0) }))
				for i = 1, NB do
					local a = (i - 0.5) * 2 * math.pi / NB
					if math.abs(math.sin(a)) > 0.2 or math.cos(a) < 0 then
						add(S.part({ shape = "Cylinder", size = Vector3.new(2.8, 0.12, 0.12), color = cG, mat = "Metal", life = L, cf = F * CFrame.new(math.sin(a) * 1.45, 1.7, -math.cos(a) * 1.45) * CFrame.Angles(0, 0, math.pi / 2) }))
					end
				end
				local door = add(S.part({ size = Vector3.new(1.3, 2.6, 0.12), color = cW, mat = "Wood", life = L }))
				local body = add(S.part({ size = Vector3.new(0.6, 0.5, 1.2), color = cG, life = L }))
				local head = add(S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = BUG, life = L }))
				local legs = {}
				for i = 1, 2 do
					legs[i] = add(S.part({ size = Vector3.new(0.15, 1.1, 0.15), color = BUG, life = L }))
				end
				-- door = apertura porta (0..1), out = grillo fuori (0..1), play = zampa che suona
				local st = { door = 0, out = 0, play = 0, hop = 0 }
				S.loop(function(dt, t)
					if not door.Parent then
						return false
					end
					local hinge = F * CFrame.new(-0.65, 1.7, -1.6)
					door.CFrame = hinge * CFrame.Angles(0, -st.door * 1.9, 0) * CFrame.new(0.65, 0, 0)
					local bc = F * CFrame.new(0, 0.8 + math.abs(math.sin(t * 6)) * 0.25 * st.hop, -st.out * 2.3)
					body.CFrame = bc
					head.CFrame = bc * CFrame.new(0, 0.2, -0.75)
					local sw = math.sin(t * 18) * 0.7 * st.play
					legs[1].CFrame = bc * CFrame.new(-0.4, 0.4, 0.2) * CFrame.Angles(0.6, 0, 0.5 + sw)
					legs[2].CFrame = bc * CFrame.new(0.4, 0.4, 0.2) * CFrame.Angles(0.6, 0, -0.5)
					return S.alive(rec)
				end, L)
				S.fx("spawn", { c = cW, pos = A, r = 2.5 })
				S.anim(0.4, function(a)
					st.door = S.ease.back(a)
				end, function()
					st.hop = 1
					S.anim(0.3, function(a)
						st.out = a
					end)
					S.say(head, "BUONASERA A TUTTI!", cG, 0.7)
				end)
				-- lo xilofono di sbarre: tre note
				G.after(0.45, function()
					if S.alive(rec) and u.alive then
						S.warn(P, 3.6, 1.35, c)
						st.play = 1
					end
				end, "grillo avviso")
				local words = { "DIN!", "DON!", "DAN!" }
				for i = 1, 3 do
					G.after(0.55 + (i - 1) * 0.3, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local from = A + UP * 2.5
						local note = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = c, neon = true, life = 1.2 })
						S.show("label", from + UP * 2, { tx = words[i], c = cG, size = 0.7 })
						S.fly(note, from, P + UP * 2.5, 0.5, 3, function()
							S.fade(note, 0.15)
							if S.alive(rec) and u.alive then
								S.show("sparkle", P + UP * 2.5, { c = c, n = 6, r = 1.5 })
								S.hit(u, P, 3.6, 3.5 * k, { knock = 10, fx = item.fx, bag = rec })
							end
						end)
					end, "grillo nota")
				end
				-- la ninna nanna
				G.after(1.9, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.play = 0
					st.hop = 0
					S.say(head, "NINNA NANNA, CRI CRI...", cG, 0.8)
					S.warn(P, 4.5, 0.8, Color3.fromRGB(170, 160, 255))
					local big = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = Color3.fromRGB(190, 180, 255), neon = true, life = 1.5 })
					S.fly(big, A + UP * 3, P + UP * 3, 0.75, 4, function()
						S.fade(big, 0.2)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("glyphs", P + UP * 3, { tx = "Z", c = Color3.fromRGB(190, 180, 255), n = 8, mode = "rise" })
						local n, list = S.hit(u, P, 4.5, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, n do
							S.status(list[j].u, "sleep", 1.6)
						end
					end)
				end, "grillo ninna")
				-- rientra e chiude
				G.after(3.0, function()
					S.anim(0.3, function(a)
						st.out = 1 - a
					end, function()
						S.anim(0.25, function(a)
							st.door = 1 - a
						end)
						S.say(A + UP * 5.5, "BUONANOTTE!", cG, 0.6)
					end)
				end, "grillo rientra")
				G.after(3.6, function()
					for i = 1, #parts do
						S.fade(parts[i], 0.3)
					end
				end, "grillo via")
			end, "gabbietta_del_grillo")
		end,
	}
end
