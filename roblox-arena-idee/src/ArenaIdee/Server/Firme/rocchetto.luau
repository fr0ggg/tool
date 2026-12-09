-- ROCCHETTO (stella Q, throw): il rocchetto che rotola srotolando il filo e impiglia parte come sempre. In
-- piu' davanti al nemico spunta il CARRARMATO DI ROCCHETTO dei giochi di una volta: un rocchetto gigante con
-- l'elastico dentro e un bastoncino di traverso. Il bastoncino gira e lo carica, "CRIC... CRIC... CRIC...",
-- poi parte piano piano ma inarrestabile lungo la corsia accesa, "TRRR...", si arrampica sul nemico,
-- "SCAVALCO!", e lo schiaccia. Dall'altra parte l'elastico si scarica: il bastoncino sbatte, "TAC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(220, 185, 130)
	local THREAD = Color3.fromRGB(220, 50, 50)
	local STICK = Color3.fromRGB(150, 105, 60)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cT = item.colors[1] or THREAD
				local cW = item.colors[2] or WOOD
				local c = G.fxColor(item.fx, cT)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = P - d * 8
				local B = P + d * 5
				local L = 3.6
				local core = S.part({ shape = "Cylinder", size = Vector3.new(3.4, 2.6, 2.6), color = cT, mat = "Fabric", life = L })
				local fl1 = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.4, 4.4), color = cW, mat = "Wood", life = L })
				local fl2 = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 4.4, 4.4), color = cW, mat = "Wood", life = L })
				local stick = S.part({ size = Vector3.new(0.35, 0.35, 5), color = STICK, mat = "Wood", life = L })
				local lane = S.part({ size = Vector3.new(3, 0.1, (B - A).Magnitude), color = c, neon = true, transp = 1, life = L })
				local st = { pos = A, y = -3, roll = 0, crank = 0, climb = 0 }
				S.loop(function()
					if not core.Parent then
						return false
					end
					local F = CFrame.lookAt(st.pos + UP * (2.2 + st.y + st.climb), st.pos + UP * (2.2 + st.y + st.climb) + d)
					local R = F * CFrame.Angles(st.roll, 0, 0)
					core.CFrame = R
					fl1.CFrame = R * CFrame.new(1.9, 0, 0)
					fl2.CFrame = R * CFrame.new(-1.9, 0, 0)
					stick.CFrame = F * CFrame.new(2.3, 0, 0) * CFrame.Angles(st.crank, 0, 0)
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.y = -3 + 3 * S.ease.back(a)
				end)
				for i = 1, 3 do
					S.seq({
						{ 0.25 + i * 0.2, function()
							S.anim(0.15, function(a)
								st.crank = (i - 1 + a) * 2.1
							end)
							S.show("label", A + UP * 6, { tx = "CRIC...", c = cW, size = 0.5 + i * 0.1 })
						end },
					})
				end
				local seen = {}
				S.seq({
					{ 0.85, function()
						lane.Transparency = 0.55
						lane.CFrame = CFrame.lookAt((A + B) / 2 + UP * 0.1, B + UP * 0.1)
						S.warn(P, 3.2, 1.05, c)
						S.say(core, "TRRR...", cT, 0.6)
						local prev = st.pos
						S.anim(1.5, function(a)
							st.pos = A:Lerp(B, a)
							st.roll = st.roll - 0.12
							st.crank = st.crank + 0.05
							local near = (Vector3.new(st.pos.X, 0, st.pos.Z) - Vector3.new(P.X, 0, P.Z)).Magnitude
							st.climb = math.max(0, 1 - near / 3) * 2.2
							if a > 0.4 and u.alive and S.alive(rec) then
								local got = S.sweep(u, prev + UP * 2.5, st.pos + UP * 2.5, 2.8, 10 * k, { knock = 8, up = 8, stun = 0.5, fx = item.fx, bag = rec }, seen)
								if #got > 0 then
									S.show("label", st.pos + UP * 7, { tx = "SCAVALCO!", c = cT, size = 1.1 })
									S.fx("thud", { pos = st.pos, r = 3 })
								end
							end
							prev = st.pos
						end)
					end },
					{ 2.4, function()
						S.fade(lane, 0.3)
						S.anim(0.2, function(a)
							st.crank = st.crank + 1.2 * a
						end, function()
							S.show("label", B + UP * 5, { tx = "TAC!", c = cW, size = 0.9 })
							S.say(core, "SCARICO!", cW, 0.5)
						end)
					end },
					{ 3.1, function()
						S.fade(core, 0.3)
						S.fade(fl1, 0.3)
						S.fade(fl2, 0.3)
						S.fade(stick, 0.3)
					end },
				})
			end, "rocchetto")
		end,
	}
end
