-- COLLA PER PARATI (stella Q, trap): il lago di colla bianca resta. In piu' accanto al nemico atterra il
-- SECCHIO della colla con il suo bastone che gira da solo: "MESCOLA... MESCOLA...". Ma la pasta fa i grumi:
-- "GRUMI!", tre palle bianche che saltano fuori e gli piovono addosso, "PLOF! PLOF! PLOF!" (il cerchio e'
-- l'avviso). "TROPPO DENSA!": il bastone salta fuori dal secchio e gli si attacca addosso, "TAC!", poi torna
-- su tirandosi dietro un filo di colla lunghissimo che lo stira verso l'alto finche' si spezza: "SPLOCK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAIL = Color3.fromRGB(160, 165, 175)
	local PASTE = Color3.fromRGB(250, 250, 240)
	local STICK = Color3.fromRGB(190, 150, 100)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or PASTE
				local cP = item.colors[2] or PAIL
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B0 = S.ground(P - d * 3 + side * 4)
				local L = 4
				local pail = S.part({ shape = "Cylinder", size = Vector3.new(3, 3.4, 3.4), color = cP, mat = "Metal", life = L })
				local top = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.1, 3.1), color = cW, life = L })
				local handle = S.part({ size = Vector3.new(3.8, 0.2, 0.2), color = Color3.fromRGB(90, 90, 95), mat = "Metal", life = L })
				local stick = S.part({ size = Vector3.new(0.35, 4, 0.35), color = STICK, mat = "Wood", life = L })
				local thread = S.part({ size = Vector3.new(0.3, 1, 0.3), color = cW, transp = 1, life = L })
				local lumps = {}
				for i = 1, 3 do
					lumps[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = cW, transp = 1, life = L })
				end
				-- st.pos: fondo del secchio; st.stir: il bastone gira; st.sp: il bastone staccato dal secchio
				local st = { pos = B0 + UP * 14, stir = 0, spin = 0, sp = nil, tilt = 0 }
				S.loop(function(dt, t)
					if not pail.Parent then
						return false
					end
					st.spin = st.spin + st.stir * dt
					local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.new(0, 1.5, 0)
					pail.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					top.CFrame = cf * CFrame.new(0, 1.35, 0) * CFrame.Angles(0, 0, math.pi / 2)
					handle.CFrame = cf * CFrame.new(0, 1.9, 0)
					if st.sp then
						stick.CFrame = CFrame.new(st.sp) * CFrame.Angles(st.tilt, 0, 0)
					else
						stick.CFrame = cf * CFrame.new(math.cos(st.spin) * 0.8, 2.6, math.sin(st.spin) * 0.8) * CFrame.Angles(math.sin(st.spin) * 0.3, 0, -math.cos(st.spin) * 0.3)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.pos = B0 + UP * (14 * (1 - a))
				end, function()
					S.fx("thud", { pos = B0, r = 2 })
					S.show("label", B0 + UP * 5, { tx = "TUNK!", c = cP, size = 0.8 })
				end)
				S.seq({
					{ 0.35, function()
						st.stir = 9
						S.say(B0 + UP * 6, "MESCOLA... MESCOLA...", cW, 0.6)
					end },
					{ 0.75, function()
						S.say(B0 + UP * 6, "GRUMI!", c, 0.5)
						S.warn(P, 3.3, 1.4, c)
					end },
				})
				for i = 1, 3 do
					local lp = lumps[i]
					S.seq({
						{ 0.75 + i * 0.12, function()
							lp.Transparency = 0
							lp.Size = Vector3.new(1.3, 1.3, 1.3)
							lp.CFrame = CFrame.new(B0 + UP * 3.4 + side * ((i - 2) * 0.7))
						end },
						{ 1.3 + i * 0.2, function()
							local from = lp.Position
							local to = P + UP * 1 + side * ((i - 2) * 0.8)
							S.fly(lp, from, to, 0.3, 4)
						end },
						{ 1.6 + i * 0.2, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", P + UP * (5 + i * 0.4), { tx = "PLOF!", c = cW, size = 0.7 })
							S.hit(u, P, 3.3, 3 * k, { knock = 0, slow = 1.5, fx = item.fx, bag = rec })
							lp.Size = Vector3.new(2.2, 0.4, 2.2)
							S.fade(lp, 0.6)
						end },
					})
				end
				S.seq({
					{ 2.0, function()
						st.stir = 0
						S.say(B0 + UP * 6, "TROPPO DENSA!", cP, 0.5)
						if e and e.alive then
							P = S.ground(G.pos(e))
						end
						S.warn(P, 3, 0.75, c)
						-- il bastone si stacca dal secchio e vola sul nemico
						local from = (pail.CFrame * CFrame.new(0, 2.6, 0)).Position
						st.sp = from
						S.anim(0.6, function(a)
							st.sp = from:Lerp(P + UP * 3, a) + UP * (4 * a * (1 - a) * 5)
							st.tilt = a * math.pi * 2
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.tilt = 0
						S.show("label", P + UP * 6, { tx = "TAC! ATTACCATO!", c = cW, size = 1.1 })
						local _, list = S.hit(u, P, 3, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							S.status(list[j].u, "glue", 0.8)
						end
						S.warn(P, 3, 0.6, c)
						thread.Transparency = 0
					end },
					{ 2.8, function()
						-- il bastone torna su verso il secchio tirando un filo di colla lunghissimo
						local A = P + UP * 3
						local top = B0 + UP * 9
						S.anim(0.6, function(a)
							st.sp = A:Lerp(top, S.ease.inOut(a))
							local foot = P + UP * (1.5 + 1.5 * a)
							local mid = (st.sp + foot) / 2
							thread.Size = Vector3.new(0.3 * (1 - a * 0.6), (st.sp - foot).Magnitude, 0.3 * (1 - a * 0.6))
							thread.CFrame = CFrame.lookAt(mid, st.sp) * CFrame.Angles(math.pi / 2, 0, 0)
						end)
						S.show("label", P + UP * 8, { tx = "STRAAACH...", c = cW, size = 0.8 })
					end },
					{ 3.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SPLOCK!", c = cW, size = 1.3 })
						S.show("props", P + UP * 3, { mode = "ball", c = cW, n = 8, size = 0.4 })
						S.hit(u, P, 3, 6 * k, { knock = 14, up = 14, stun = 0.5, fx = item.fx, bag = rec })
						S.fade(thread, 0.2)
					end },
					{ 3.65, function()
						for _, p in ipairs({ pail, top, handle, stick, thread }) do
							S.fade(p, 0.35)
						end
					end },
				})
			end, "colla_parati")
		end,
	}
end
