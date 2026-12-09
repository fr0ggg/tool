-- SCALDASALVIETTE (stella S, build): il termoarredo con gli asciugamani tiepidi che curano chi sta vicino resta.
-- In piu' l'asciugamano appena scaldato si piega da solo come negli alberghi eleganti e diventa un CIGNO DI
-- SPUGNA: "ORIGAMI!". Il cigno zampetta fino al nemico e gli avvolge il collo attorno in un abbraccio tiepido
-- (il cerchio avvisa): "COCCOLA!", e lui, tutto beato, si appisola: "CHE TEPORE...". Poi il cigno apre le ali
-- di spugna e le sbatte forte: "FLAP! FLAP!", una folata morbida che lo spazza via. Alla fine torna al suo posto.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TOWEL = Color3.fromRGB(250, 245, 238)
	local ROSY = Color3.fromRGB(255, 190, 170)
	local BEAK = Color3.fromRGB(255, 170, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cT = item.colors[1] or TOWEL
				local c = G.fxColor(item.fx, ROSY)
				local e = S.enemy(u, 55)
				local A = S.ground(spot) + dir * 2
				local P = S.ground(e and G.pos(e) or spot + dir * 12)
				local L = 3.9
				local sheet = S.part({ size = Vector3.new(3.2, 4, 0.2), color = cT, mat = "Fabric", life = L, cf = S.face(A + UP * 3, dir) })
				local body = S.part({ shape = "Ball", size = Vector3.new(2.6, 1.8, 3.4), color = cT, mat = "Fabric", transp = 1, life = L })
				local neck = {}
				for i = 1, 4 do
					neck[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cT, mat = "Fabric", transp = 1, life = L })
				end
				local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.35, 0.7), color = BEAK, transp = 1, life = L })
				local wings = {}
				for i = 1, 2 do
					wings[i] = S.part({ size = Vector3.new(2.4, 0.2, 2.6), color = cT, mat = "Fabric", transp = 1, life = L })
				end
				-- pos = dove sta il cigno, face = verso, hug = 0..1 collo avvolto, flap = angolo delle ali
				local st = { pos = A, face = dir, hug = 0, flap = 0.2, bob = 0, on = false }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					if st.on then
						local cf = S.face(st.pos + UP * (1 + math.abs(math.sin(t * 10)) * st.bob), st.face)
						body.CFrame = cf
						local tgt = e and e.alive and G.pos(e) or P + UP * 2
						for i = 1, 4 do
							local f = i / 4
							local free = (cf * CFrame.new(0, 0.6 + f * 2.2, -1.2 - math.sin(f * 2.5) * 0.9)).Position
							local an = f * math.pi * 1.6 + t * 2
							local wrap = tgt + Vector3.new(math.cos(an) * 1.4, 0.8 + f * 0.6, math.sin(an) * 1.4)
							neck[i].CFrame = CFrame.new(free:Lerp(wrap, st.hug * f))
						end
						beak.CFrame = CFrame.lookAt(neck[4].Position, neck[4].Position + st.face) * CFrame.new(0, 0, -0.55) * CFrame.Angles(0, math.pi, 0)
						wings[1].CFrame = cf * CFrame.new(1.1, 0.5, 0.3) * CFrame.Angles(0, 0, st.flap) * CFrame.new(1.1, 0, 0)
						wings[2].CFrame = cf * CFrame.new(-1.1, 0.5, 0.3) * CFrame.Angles(0, 0, -st.flap) * CFrame.new(-1.1, 0, 0)
					end
					return S.alive(rec)
				end, L)
				local function setT(tr)
					body.Transparency = tr
					beak.Transparency = tr
					for i = 1, 4 do
						neck[i].Transparency = tr
					end
					for i = 1, 2 do
						wings[i].Transparency = tr
					end
				end
				S.show("bubble", A + UP * 6, { tx = "ASCIUGAMANO CALDO... ORIGAMI!", c = c })
				S.show("sparkle", A + UP * 3, { c = c, n = 8 })
				S.anim(0.35, function(a)
					sheet.Size = Vector3.new(3.2 - a * 1.6, 4 - a * 3, 0.2 + a * 1.2)
					sheet.CFrame = S.face(A + UP * (3 - a * 2), dir) * CFrame.Angles(0, a * math.pi * 2, 0)
				end, function()
					sheet:Destroy()
					st.on = true
					setT(0)
				end)
				S.seq({
					{ 0.45, function()
						st.bob = 0.35
						S.say(body, "QUA QUA... TIEPIDO!", cT, 0.7)
						local a0 = st.pos
						S.anim(0.75, function(a)
							if e and e.alive and a < 0.6 then
								P = S.ground(G.pos(e))
							end
							local d = G.flatDir(a0, P)
							if d.Magnitude > 0.1 then
								st.face = d
								st.pos = a0:Lerp(P - d * 2.6, a)
							end
						end)
					end },
					{ 1.0, function()
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 1.2, function()
						st.bob = 0
						S.anim(0.4, function(a)
							st.hug = S.ease.out(a)
						end)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "COCCOLA!", c = c, size = 1 })
						S.show("glyphs", P + UP * 2, { tx = "zZ", c = cT, n = 5, mode = "rise" })
						local n, list = S.hit(u, P, 3.5, 4 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "sleep", 0.8, 1, u)
						end
						if n > 0 then
							S.say(P + UP * 4, "CHE TEPORE...", ROSY, 0.8)
						end
					end },
					{ 1.9, function()
						S.warn(P, 5, 0.6, c)
						S.anim(0.3, function(a)
							st.hug = 1 - a
							st.flap = 0.2 + a * 1.1
						end)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.4, function(a)
							st.flap = 1.3 * math.abs(math.cos(a * math.pi * 2))
						end)
						S.show("label", P + UP * 7, { tx = "FLAP! FLAP!", c = cT, size = 1.3 })
						S.show("ring", P + UP * 1.5, { c = c, r = 6 })
						S.fx("pulse", { c = cT, pos = P + UP, r = 5 })
						S.hit(u, P, 5, 9 * k, { knock = 44, up = 8, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.say(body, "BUON BAGNO!", c, 0.6)
						S.fade(body, 0.5)
						S.fade(beak, 0.5)
						for i = 1, 4 do
							S.fade(neck[i], 0.5)
						end
						for i = 1, 2 do
							S.fade(wings[i], 0.5)
						end
					end },
				})
			end, "scaldasalviette")
		end,
	}
end
