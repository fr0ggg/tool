-- SCATOLA DELLE RISATE (stella M, build): la cassa delle risate registrate resta. In piu' accanto a te
-- salta fuori una scatola gialla con gli occhietti che ride da sola: "HAI SENTITO QUESTA?". Ride cosi'
-- tanto che ROTOLA DAL RIDERE lungo la corsia accesa fino al nemico, travolgendolo. Li' si ferma, spalanca
-- il coperchio come una boccona ("AH AH AH!", il cerchio e' l'avviso)... e SI PIEGA IN DUE dalle risate
-- proprio sopra di lui: "CLAP!", e il nemico, contagiato, ride confuso tra i "HA HA" che saltano fuori.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local BLACK = Color3.fromRGB(30, 30, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YELLOW
			local cB = item.colors[2] or BLACK
			local c = G.fxColor(item.fx, cY)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local me = G.pos(u)
				local e = S.enemy(u, 55)
				local d = e and G.flatDir(me, G.pos(e)) or dir
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(me + d * 3 - side * 2.5)
				local P = S.ground(e and G.pos(e) or (A + d * 14))
				local dd = G.flatDir(A, P)
				if dd.Magnitude < 0.1 then
					dd = d
				end
				local Fr = CFrame.lookAt(Vector3.new(), dd)
				local B = P - dd * 2.6
				local L = 3.5
				local bottom = S.part({ size = Vector3.new(3, 1.5, 3), color = cY, life = L })
				local top = S.part({ size = Vector3.new(3, 1.5, 3), color = cY, life = L })
				local grill = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 1.2, 1.2), color = cB, life = L })
				local eyeL = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cB, life = L })
				local eyeR = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cB, life = L })
				local st = { pos = A, roll = 0, lean = 0, mouth = 0, shake = 0 }
				S.loop(function(dt, t)
					if not bottom.Parent then
						return false
					end
					local jig = math.sin(t * 30) * 0.06 * st.shake
					local base = CFrame.new(st.pos) * Fr * CFrame.Angles(0, 0, jig)
					local cf
					if st.roll ~= 0 then
						cf = base * CFrame.new(0, 1.5, 0) * CFrame.Angles(-st.roll, 0, 0)
					else
						cf = base * CFrame.new(0, 0, -1.5) * CFrame.Angles(-st.lean, 0, 0) * CFrame.new(0, 1.5, 1.5)
					end
					bottom.CFrame = cf * CFrame.new(0, -0.75, 0)
					top.CFrame = cf * CFrame.new(0, 0, 1.5) * CFrame.Angles(st.mouth, 0, 0) * CFrame.new(0, 0.75, -1.5)
					grill.CFrame = bottom.CFrame * CFrame.new(0, 0, -1.55) * CFrame.Angles(0, math.pi / 2, 0)
					eyeL.CFrame = top.CFrame * CFrame.new(-0.7, 0.2, -1.5)
					eyeR.CFrame = top.CFrame * CFrame.new(0.7, 0.2, -1.5)
					return S.alive(rec)
				end, L)
				st.shake = 1
				S.say(top, "HAI SENTITO QUESTA?", cY, 0.8)
				S.fx("line", { from = A + UP * 0.2, to = B + UP * 0.2, c = c, w = 3 })
				S.warn(A:Lerp(B, 0.5), 3, 0.6, c)
				S.warn(P, 3.2, 0.6, c)
				local seen = {}
				S.seq({
					{ 0.25, function()
						S.show("label", A + UP * 5, { tx = "AH... AH AH...", c = cY, size = 0.7 })
					end },
					{ 0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", A + UP * 6, { tx = "AHAHAHAH!", c = cY, size = 1 })
						local prev = A + UP * 1.5
						S.anim(0.6, function(a)
							st.pos = A:Lerp(B, a)
							st.roll = a * math.pi * 2
							local now = st.pos + UP * 1.5
							if u.alive then
								S.sweep(u, prev, now, 1.8, 3 * k, { knock = 10, fx = item.fx, bag = rec }, seen)
							end
							prev = now
						end, function()
							st.roll = 0
						end)
					end },
					{ 1.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(top, "AH AH AH!", cY, 0.7)
						S.anim(0.3, function(a)
							st.mouth = 1.7 * S.ease.back(a)
						end)
						S.warn(P, 3.4, 0.65, c)
					end },
					{ 1.65, function()
						S.anim(0.25, function(a)
							st.lean = 1.4 * a * a
							st.mouth = 1.7 * (1 - a)
						end)
					end },
					{ 1.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "CLAP!", c = cY, size = 1.4 })
						S.show("glyphs", P + UP * 4, { tx = "HA", c = cY, n = 8 })
						S.shake(P, 0.4)
						local _, list = S.hit(u, P, 3.4, 8 * k, { knock = 14, stun = 0.4, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "confuse", 2, 1, u)
						end
					end },
					{ 2.3, function()
						S.anim(0.3, function(a)
							st.lean = 1.4 * (1 - a)
						end)
						S.say(top, "OH, CHE RIDERE!", cY, 0.7)
					end },
					{ 2.9, function()
						st.shake = 0
						S.fade(bottom, 0.3)
						S.fade(top, 0.3)
						S.fade(grill, 0.3)
						S.fade(eyeL, 0.3)
						S.fade(eyeR, 0.3)
					end },
				})
			end, "scatola delle risate")
		end,
	}
end
