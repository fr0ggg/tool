-- SABBIERA (stella K, trappola): la sabbiera dove si affonda fino alle ginocchia resta. In piu' dalla
-- sabbiera vola fuori una PALETTA di plastica gigante che si pianta dietro al nemico: "SCAVA SCAVA!",
-- scava due volte (la chiazza di sabbia e il cerchio sono l'avviso), poi gli si infila sotto i piedi e
-- "OPLA'!" lo lancia in aria con tutto il mucchio. Il mucchio ricade proprio su di lui: "SEPOLTO!",
-- e resta li' come una montagnola che rallenta finche' non si sbriciola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(230, 200, 140)
	local BLADE = Color3.fromRGB(240, 70, 60)
	local GRIP = Color3.fromRGB(255, 210, 50)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cS = item.colors[1] or SAND
			local c = G.fxColor(item.fx, BLADE)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local f = -d
				local blade = S.part({ size = Vector3.new(2.6, 3, 0.3), color = c, life = 3.9 })
				local stick = S.part({ shape = "Cylinder", size = Vector3.new(6, 0.45, 0.45), color = GRIP, life = 3.9 })
				local grip = S.part({ size = Vector3.new(1.8, 0.45, 0.45), color = GRIP, life = 3.9 })
				local patch = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 1, 1), color = cS, mat = "Sand", life = 2.4 })
				-- R = punta della paletta, phi = inclinazione del manico (0 = dritta)
				local st = { R = S.ground(spot) + UP * 8, phi = 0, patch = 0 }
				S.loop(function()
					if not blade.Parent then
						return false
					end
					local cf = CFrame.lookAt(st.R, st.R + f) * CFrame.Angles(st.phi, 0, 0)
					blade.CFrame = cf * CFrame.new(0, 1.5, 0)
					stick.CFrame = cf * CFrame.new(0, 6, 0) * CFrame.Angles(0, 0, math.pi / 2)
					grip.CFrame = cf * CFrame.new(0, 9.1, 0)
					if patch.Parent then
						local r = 1 + 8 * st.patch
						patch.Size = Vector3.new(0.12, r, r)
						patch.CFrame = CFrame.new(P + UP * 0.07) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return true
				end, 3.9)
				local plant = P + d * 3.5
				local from = st.R
				S.anim(0.35, function(a)
					st.R = from:Lerp(plant, a) + UP * (5 * math.sin(math.pi * a))
					st.phi = -0.6 * (1 - a)
				end, function()
					S.show("label", plant + UP * 6, { tx = "STOC!", c = c, size = 0.7 })
					S.fx("thud", { pos = plant, r = 2 })
				end)
				S.say(grip, "SCAVA SCAVA!", c, 1)
				S.warn(P, 4, 1.15, cS)
				S.anim(1, function(a)
					st.patch = a
				end)
				-- due palettate di prova
				for i = 1, 2 do
					S.seq({ { 0.35 + (i - 1) * 0.4, function()
						if not blade.Parent then
							return
						end
						S.anim(0.35, function(a)
							st.phi = 0.45 * math.sin(math.pi * a)
						end)
						S.show("props", plant + UP, { mode = "cube", c = cS, n = 5, size = 0.4 })
					end } })
				end
				S.seq({
					{ 1.15, function()
						S.anim(0.2, function(a)
							st.R = plant:Lerp(P - d * 1, a)
							st.phi = 1.25 * a
						end)
					end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "OPLA'!", c = GRIP, size = 1.2 })
						S.hit(u, P, 4, 7 * k, { knock = 8, up = 42, fx = item.fx, bag = rec })
						S.fade(patch, 0.3)
						local heap = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cS, mat = "Sand", life = 1.3 })
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						S.fly(heap, P + UP * 2, Q + UP * 1.5, 1.05, 14, function()
							S.remove(heap)
						end)
						local r0 = st.R
						S.anim(0.4, function(a)
							st.R = r0:Lerp(plant + UP * 3, a)
							st.phi = 1.25 - 2.4 * a
						end)
						G.after(0.4, function()
							if S.alive(rec) then
								S.warn(Q, 3.5, 0.6, cS)
							end
						end, "sabbiera avviso")
						G.after(1.05, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Q + UP * 6, { tx = "SEPOLTO!", c = cS, size = 1.1 })
							S.fx("poof", { c = cS, pos = Q, r = 3 })
							S.hit(u, Q, 3.5, 5 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
							local mound = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6), color = cS, mat = "Sand", life = 1.6, cf = CFrame.new(Q) })
							G.after(1, function()
								S.show("props", Q + UP, { mode = "cube", c = cS, n = 8, size = 0.5 })
								S.fade(mound, 0.5)
							end, "sabbiera frana")
						end, "sabbiera sepolto")
					end },
					{ 3.2, function()
						S.fade(blade, 0.4)
						S.fade(stick, 0.4)
						S.fade(grip, 0.4)
					end },
				})
			end, "sabbiera")
		end,
	}
end
