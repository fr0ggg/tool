-- VERNICE ROVESCIATA (stella N, trap): le pozze che confondono restano. In piu' tra te e il nemico un
-- barattolo si rovescia, "OPS!", e la vernice scorre in un lungo TAPPETO a righe arcobaleno che arriva fin
-- sotto di lui (il cerchio e' l'avviso). Poi la pozza si ARROTOLA da sola come un tappeto, "ROTOLA
-- ROTOLA!", sempre piu' grossa, e lo impacchetta dentro il rotolo colorato. Il rotolo trema... e si
-- srotola di scatto in avanti, "SROTOLONE!", sparandolo via tutto colorato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAIN = { Color3.fromRGB(235, 60, 70), Color3.fromRGB(250, 210, 50), Color3.fromRGB(60, 140, 235) }
	local CAN = Color3.fromRGB(200, 205, 210)
	local LEN = 11
	local AT = 9

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.7
			rec.expires = G.now() + 3.7
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cols = { item.colors[1] or RAIN[1], RAIN[2], RAIN[3] }
			local c = G.fxColor(item.fx, cols[1])
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local A = S.ground(P - d * AT)
				local L = 3.4
				local st = { s0 = 0, s1 = 0, r = -1, D = 1, ang = 0, shake = 0, tip = 0 }
				local can = S.part({ shape = "Cylinder", size = Vector3.new(2.2, 2, 2), color = item.colors[2] or CAN, mat = "Metal", life = L })
				local strip, roll = {}, {}
				for i = 1, 3 do
					strip[i] = S.part({ size = Vector3.new(1.4, 0.12, 0.1), color = cols[i], transp = 1, life = L })
					roll[i] = S.part({ shape = "Cylinder", size = Vector3.new(4 + i * 0.1, 1, 1), color = cols[i], transp = 1, life = L })
				end
				S.loop(function(dt, t)
					if st.done or not strip[1].Parent then
						return false
					end
					if can.Parent then
						can.CFrame = CFrame.lookAt(A - d * 1.2 + UP * 1, A + UP * 1) * CFrame.Angles(-st.tip, 0, 0) * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2)
					end
					local len = st.s1 - st.s0
					for i = 1, 3 do
						local mid = A + d * ((st.s0 + st.s1) / 2) + side * ((i - 2) * 1.4) + UP * 0.08
						strip[i].Size = Vector3.new(1.4, 0.12, math.max(0.1, len))
						strip[i].CFrame = CFrame.lookAt(mid, mid + d)
						strip[i].Transparency = (len > 0.15) and 0 or 1
						local dia = st.D * (1.1 - i * 0.25)
						roll[i].Size = Vector3.new(4 + i * 0.1, dia, dia)
						local rp = A + d * st.r + UP * (st.D / 2) + side * (math.sin(t * 40) * 0.25 * st.shake)
						roll[i].CFrame = CFrame.lookAt(rp, rp + d) * CFrame.Angles(-st.ang, 0, 0)
						roll[i].Transparency = (st.r >= 0) and 0 or 1
					end
					return S.alive(rec)
				end, L)
				-- il barattolo si rovescia e la vernice scorre
				S.say(A + UP * 4, "OPS!", c, 0.5)
				S.anim(0.3, function(a)
					st.tip = 1.5 * S.ease.bounce(a)
				end)
				G.after(0.3, function()
					if not S.alive(rec) then
						return
					end
					S.warn(P, 4.5, 1.4, c)
					S.anim(0.5, function(a)
						st.s1 = LEN * a
					end)
				end, "vernice scorre")
				-- si arrotola fino a lui
				G.after(0.9, function()
					if not S.alive(rec) then
						return
					end
					S.say(A + UP * 5, "ROTOLA ROTOLA!", cols[2], 0.6)
					S.fade(can, 0.4)
					S.anim(0.8, function(a)
						st.r = AT * a
						st.s0 = st.r
						st.D = 1 + 4 * a
						st.ang = st.r / 1.2
					end)
				end, "vernice arrotola")
				G.after(1.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * 7, { tx = "IMPACCHETTATO!", c = cols[3], size = 1.1 })
					S.hit(u, P, 4.5, 5 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = rec })
					st.shake = 1
				end, "vernice pacco")
				G.after(1.8, function()
					if S.alive(rec) and u.alive then
						S.warn(P, 5, 0.6, c)
					end
				end, "vernice avviso")
				-- srotolone
				G.after(2.4, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					st.shake = 0
					S.show("label", P + UP * 7, { tx = "SROTOLONE!", c = c, size = 1.3 })
					S.show("props", P + UP * 2, { c = cols[2], n = 10, mode = "ball", size = 0.5 })
					local _, list = S.hit(u, P, 5, 8 * k, { knock = 30, up = 12, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 2.2, 1, u)
					end
					st.s0 = AT
					S.anim(0.4, function(a)
						st.r = AT + 8 * a
						st.s1 = st.r
						st.D = 5 - 4.4 * a
						st.ang = st.r / 1.2
					end, function()
						st.done = true
						for i = 1, 3 do
							S.fade(strip[i], 0.5)
							S.fade(roll[i], 0.3)
						end
					end)
				end, "vernice srotolone")
			end, "vernice")
		end,
	}
end
