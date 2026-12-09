-- MOSTRO NELL'ARMADIO (stella E, trappola): metti un armadio con l'anta socchiusa e due occhi gialli che
-- seguono il nemico piu' vicino. Se qualcuno e' a tiro l'anta cigola ("CRIIIC..."), a terra si accende la
-- riga dove arrivera' il braccio, poi una lunga mano pelosa schizza fuori, afferra e TIRA il malcapitato
-- davanti all'armadio: l'anta gli sbatte in faccia ("SBAM!") e lo spara via. Se nessuno e' a tiro,
-- l'armadio si alza su due zampette e si avvicina di nascosto, "TIP TAP TIP TAP".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(80, 55, 40)
	local FUR = Color3.fromRGB(110, 70, 140)
	local EYE = Color3.fromRGB(255, 220, 50)
	local REACH = 14

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 9
			rec.expires = G.now() + 9
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local wood = item.colors[1] or WOOD
			local fur = item.colors[2] or FUR
			local eye = G.fxColor(item.fx, item.colors[3] or EYE)
			local H = 6.5
			local box = S.model(item, { height = H })
			S.place(box, S.face(S.ground(spot), dir))
			S.fx("spawn", { pos = S.ground(spot), r = 3, c = fur })
			-- interno buio, anta sinistra chiusa e anta destra socchiusa
			S.lid(box, { size = Vector3.new(3.9, 5.6, 0.05), pos = Vector3.new(0, 3.4, -1.16), color = Color3.fromRGB(20, 12, 25) })
			S.lid(box, { size = Vector3.new(1.95, 5.6, 0.12), pos = Vector3.new(-0.99, 3.4, -1.24), hinge = Vector3.new(-0.97, 0, 0), axis = "y", color = wood, mat = "Wood" })
			local door = S.lid(box, { size = Vector3.new(1.95, 5.6, 0.12), pos = Vector3.new(0.99, 3.4, -1.24), hinge = Vector3.new(0.97, 0, 0), axis = "y", color = wood, mat = "Wood" })
			door:open(0.3, -25)
			local eyes = {}
			for i = 1, 2 do
				eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.45, 0.3, 0.3), color = eye, neon = true })
			end
			local arm = S.part({ size = Vector3.new(0.9, 0.9, 1), color = fur, mat = "Fabric", transp = 1 })
			local legs = nil
			local st = { mode = "idle", next = G.now() + 0.3, look = Vector3.new(), armLen = 0, armTo = nil }
			local function front()
				return (S.cf(box) * CFrame.new(0.5, 0, -2.2)).Position
			end
			S.say(box, "...", eye, 0.8)
			S.loop(function(dt, t)
				if not (S.alive(rec) and box.Parent and u.alive) then
					if legs then
						legs:stop()
					end
					S.remove(eyes[1])
					S.remove(eyes[2])
					S.remove(arm)
					if box.Parent then
						door:close(0.2)
						S.fade(box, 0.5)
					end
					return false
				end
				local cf = S.cf(box)
				local e = G.nearestEnemy(u.team, cf.Position, 40)
				-- gli occhi seguono il nemico
				local want = Vector3.new()
				if e then
					local l = cf:PointToObjectSpace(G.pos(e))
					want = Vector3.new(math.clamp(l.X * 0.05, -0.2, 0.2), math.clamp(l.Y * 0.03, -0.15, 0.15), 0)
				end
				st.look = st.look:Lerp(want, math.min(1, dt * 6))
				local blink = (math.floor(t * 1.3) % 4 == 0 and (t * 1.3) % 1 < 0.12) and 0.05 or 0.3
				for i = 1, 2 do
					eyes[i].Size = Vector3.new(0.45, blink, 0.3)
					eyes[i].CFrame = cf * CFrame.new(0.45 + (i - 1.5) * 0.55 + st.look.X, 4.3 + st.look.Y, -1.1)
				end
				-- il braccio peloso
				if st.armTo and st.armLen > 0.2 then
					local a = front() + UP * 3
					local b = a + (st.armTo - a).Unit * st.armLen
					arm.Transparency = 0
					arm.Size = Vector3.new(0.9, 0.9, st.armLen)
					arm.CFrame = CFrame.lookAt((a + b) / 2, b)
				else
					arm.Transparency = 1
				end
				if st.mode ~= "idle" or G.now() < st.next or not e then
					return true
				end
				local ep = G.pos(e)
				local dist = (S.ground(ep) - S.ground(front())).Magnitude
				if dist <= REACH then
					-- CRIIIC: l'anta si apre, riga d'avviso fino al bersaglio (ferma)
					st.mode = "grab"
					local a = S.ground(front())
					local tp = S.ground(ep)
					door:open(0.5, -75)
					S.say(box, "CRIIIC...", eye, 0.7)
					for j = 1, 3 do
						S.warn(a:Lerp(tp, j / 3), 1.8, 0.65, eye)
					end
					S.seq({
						{ 0.65, function()
							if not (S.alive(rec) and box.Parent) then
								return
							end
							st.armTo = tp + UP * 2
							local full = (tp - a).Magnitude + 1
							S.anim(0.15, function(x)
								st.armLen = full * x
							end, function()
								local hand = tp + UP * 0.5
								local got = S.targets(u.team, tp, 2.6)
								if #got == 0 then
									S.say(hand, "MANCATO...", eye, 0.6)
								end
								for j = 1, #got do
									local v = got[j].u
									S.hitOne(u, v, 6 * k, { knock = 0, fx = item.fx, bag = rec })
									if v.alive then
										G.knock(v, G.flatDir(tp, a) * 55 + UP * 12)
									end
								end
								S.warn(a, 4, 0.6, eye)
								S.anim(0.4, function(x)
									st.armLen = full * (1 - x)
								end, function()
									st.armTo = nil
								end)
							end)
						end },
						{ 1.4, function()
							if not (S.alive(rec) and box.Parent) then
								return
							end
							door:close(0.12)
							local a2 = S.ground(front())
							S.show("label", a2 + UP * 5, { tx = "SBAM!", c = eye })
							S.shake(a2, 1)
							S.hit(u, a2, 4, 6 * k, { knock = 65, up = 25, stun = 0.6, fx = item.fx, bag = rec })
						end },
						{ 1.7, function()
							if box.Parent then
								door:open(0.3, -25)
							end
							st.mode = "idle"
							st.next = G.now() + 1.6
						end },
					})
				elseif dist < 38 then
					-- nessuno a tiro: zampette e TIP TAP verso il nemico
					st.mode = "walk"
					if not legs then
						legs = S.legs(box, { n = 2, len = 1.4, color = fur })
					end
					S.say(box, "TIP TAP TIP TAP", eye, 1)
					local goal = S.ground(ep + G.flatDir(ep, cf.Position) * (REACH - 4))
					legs:go(goal, 9, function()
						st.mode = "idle"
						st.next = G.now() + 0.2
					end)
					G.after(3, function()
						if st.mode == "walk" then
							st.mode = "idle"
						end
					end, "firma")
				end
				return true
			end, 9.5)
		end,
	}
end
