-- CUNEO (stella Q, trap): i cunei che bloccano i piedi restano. In piu' accanto al nemico spunta una PORTA
-- con il suo telaio, e c'e' corrente: "C'E' CORRENTE!". La porta sbatte avanti e indietro e gli arriva
-- addosso, "SBAM!" (il cerchio e' l'avviso). Allora arriva il CUNEO gigante che scivola sotto la porta e
-- la ferma: "STOP!". Ma il vento soffia sempre piu' forte, "FFFUUU...", la porta spinge, spinge... e il
-- cuneo schizza via come un nocciolo strizzato, dritto sul nemico: "PTUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOOR = Color3.fromRGB(120, 175, 210)
	local FRAME = Color3.fromRGB(240, 240, 235)
	local WOOD = Color3.fromRGB(205, 165, 110)
	local KNOB = Color3.fromRGB(230, 190, 60)
	local W = 4.6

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
				local cW = item.colors[1] or WOOD
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 120, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- cardine oltre il nemico: la porta spazza da "chiusa" (-side) ad "aperta" (verso di te)
				local H = P + side * 1.8 + d * 1.8
				local HF = S.face(H, d)
				local L = 4
				local door = S.part({ size = Vector3.new(W, 7, 0.4), color = DOOR, mat = "Wood", life = L })
				local knob = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = KNOB, mat = "Metal", life = L })
				local post1 = S.part({ size = Vector3.new(0.5, 7.6, 0.6), color = FRAME, life = L })
				local post2 = S.part({ size = Vector3.new(0.5, 7.6, 0.6), color = FRAME, life = L })
				local top = S.part({ size = Vector3.new(W + 1, 0.5, 0.6), color = FRAME, life = L })
				local wedge = S.part({ shape = "Wedge", size = Vector3.new(1.6, 1.2, 3), color = cW, mat = "Wood", life = L })
				-- st.ang: apertura della porta (gradi); st.up: uscita da terra; st.amp: tremolio della porta
				local st = { ang = 10, up = 0, amp = 0, wcf = nil, shut = false }
				S.loop(function(dt, t)
					if not door.Parent then
						return false
					end
					local y = -7.6 + 7.6 * st.up
					local base = HF * CFrame.new(0, y, 0)
					local ang = math.rad(st.ang + math.sin(t * 50) * st.amp)
					local D = base * CFrame.Angles(0, ang, 0)
					door.CFrame = D * CFrame.new(-W / 2, 3.6, 0)
					knob.CFrame = D * CFrame.new(-W + 0.5, 3.3, 0.35)
					post1.CFrame = base * CFrame.new(0.3, 3.8, 0)
					post2.CFrame = base * CFrame.new(-W - 0.3, 3.8, 0)
					top.CFrame = base * CFrame.new(-W / 2, 7.85, 0)
					if st.wcf then
						wedge.CFrame = st.wcf
					end
					return S.alive(rec)
				end, L)
				wedge.CFrame = CFrame.new(P + UP * -5)
				S.anim(0.35, function(a)
					st.up = S.ease.out(a)
				end)
				S.say(top, "C'E' CORRENTE!", DOOR, 0.8)
				S.warn(P, 3.5, 0.75, c)
				S.anim(0.6, function(a)
					st.ang = 10 + 25 * math.sin(a * math.pi * 2)
				end)
				local function slam(to, t)
					local from = st.ang
					S.anim(t, function(a)
						st.ang = from + (to - from) * S.ease.inOut(a)
					end)
				end
				S.seq({
					{ 0.6, function()
						slam(100, 0.22)
					end },
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "SBAM!", c = DOOR, size = 1.1 })
						S.hit(u, P, 3.5, 4 * k, { knock = 6, fx = item.fx, bag = rec })
						S.warn(P, 3.5, 0.65, c)
					end },
					{ 0.95, function()
						slam(0, 0.4)
					end },
					{ 1.35, function()
						-- il cuneo arriva strisciando da te sotto la porta
						local jam = HF * CFrame.Angles(0, math.rad(40), 0) * CFrame.new(-W + 0.4, 0.6, 0.9)
						local from = G.pos(u) + d * 2
						from = Vector3.new(from.X, jam.Position.Y, from.Z)
						local to = jam.Position
						local look = G.flatDir(from, to)
						if look.Magnitude < 0.1 then
							look = d
						end
						S.say(P + UP * 4, "ZZZIP!", cW, 0.4)
						S.anim(0.25, function(a)
							st.wcf = CFrame.lookAt(from:Lerp(to, a), from:Lerp(to, a) + look)
						end)
						slam(40, 0.25)
					end },
					{ 1.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "STOP!", c = cW, size = 1.1 })
						S.hit(u, P, 3.5, 3 * k, { knock = 2, stun = 0.6, fx = item.fx, bag = rec })
					end },
					{ 1.9, function()
						S.say(top, "FFFUUU...", Color3.fromRGB(200, 230, 255), 0.8)
						S.show("smoke", H + UP * 3, { c = Color3.fromRGB(230, 240, 255), n = 5 })
						S.warn(P, 4, 0.8, c)
						S.anim(0.8, function(a)
							st.amp = 6 * a
						end)
					end },
					{ 2.7, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.amp = 0
						slam(0, 0.15)
						local from = st.wcf and st.wcf.Position or P
						local fly = G.flatDir(from, P)
						if fly.Magnitude < 0.1 then
							fly = d
						end
						local to = S.ground(P + fly * 12) + UP * 0.6
						S.anim(0.45, function(a)
							local p = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
							st.wcf = CFrame.lookAt(p, p + fly) * CFrame.Angles(a * math.pi * 4, 0, 0)
						end)
						S.show("label", P + UP * 7, { tx = "PTUI!", c = c, size = 1.4 })
						S.fx("blast", { c = cW, pos = P + UP, r = 3 })
						S.hit(u, P, 4, 9 * k, { knock = 20, up = 6, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.show("label", H + UP * 8, { tx = "SBAM!", c = DOOR, size = 0.9 })
					end },
					{ 3.3, function()
						for _, p in ipairs({ door, knob, post1, post2, top, wedge }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "cuneo")
		end,
	}
end
