-- MAIONESE (stella H, trappola): il flacone si capovolge davanti a te e spreme fuori una palla di maionese
-- con due occhietti matti: "MAIONESE IMPAZZITA!". La palla saltella a zig-zag verso il nemico, e ogni
-- salto ha il suo cerchio d'avviso e lascia una pozza scivolosa. L'ultimo salto gli piomba addosso:
-- "SPLAT!", chi c'e' sotto scivola col sedere per terra e resta appiccicato: "SCIVOLONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CREAM = Color3.fromRGB(250, 240, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local cm = item.colors[1] or CREAM
			local c = G.fxColor(item.fx, cm)
			local fwd = dir or S.dir(u, rec.ps.aim)
			local side = Vector3.new(-fwd.Z, 0, fwd.X)
			local B = 2.6 * s
			-- il flacone capovolto che spreme
			local A = S.ground(G.pos(u) + fwd * 4)
			local bottle = S.model(item, { height = 4 * s })
			S.place(bottle, S.face(A + UP * (B + 4.5 * s), fwd) * CFrame.Angles(math.pi, 0, 0))
			S.remove(bottle, 1.2)
			local blob = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = cm, mat = "Glass", life = 3.4 })
			local eyes = {}
			for j = 1, 2 do
				eyes[j] = S.part({ shape = "Ball", size = Vector3.new(0.55, 0.55, 0.55), color = Color3.fromRGB(20, 20, 20), life = 3.4 })
			end
			local st = { pos = A + UP * B / 2, sq = 1, look = fwd }
			S.loop(function(dt, t)
				if not blob.Parent then
					return false
				end
				local r = blob.Size.X / 2
				blob.CFrame = CFrame.new(st.pos)
				for j = 1, 2 do
					local wob = Vector3.new(math.sin(t * 17 + j * 2), math.cos(t * 13 + j), 0) * 0.15
					eyes[j].CFrame = CFrame.new(st.pos + st.look * r * 0.85 + side * (j - 1.5) * r * 0.7 + UP * r * 0.35 + wob)
				end
				return true
			end, 3.4)
			S.anim(0.3, function(a)
				local d = 0.4 + (B - 0.4) * S.ease.back(a)
				blob.Size = Vector3.new(d, d, d)
			end)
			S.say(u.model, "MAIONESE IMPAZZITA!", cm, 0.9)
			-- tre salti a zig-zag: l'ultimo si blocca sul nemico quando appare il suo cerchio
			local function hop(n)
				if not (S.alive(rec) and u.alive and blob.Parent) then
					return
				end
				local e = S.enemy(u, 50)
				local E = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
				local from = st.pos
				local to
				if n == 3 then
					to = E
				else
					local f = (n == 1) and 0.35 or 0.5
					to = S.ground(S.ground(from):Lerp(E, f) + side * ((n == 1) and 4 or -4))
				end
				local r = (n == 3) and 4.5 or 3
				S.warn(to, r, 0.6, c)
				st.look = G.flatDir(from, to)
				S.anim(0.6, function(a)
					st.pos = from:Lerp(to + UP * B / 2, a) + UP * (6 * 4 * a * (1 - a))
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, r * 2, r * 2), color = cm, transp = 0.2, life = 2,
						cf = CFrame.new(to + UP * 0.08) * CFrame.Angles(0, 0, math.rad(90)) })
					S.anim(0.15, function(a)
						local d = B * (1 + 0.3 * math.sin(a * math.pi))
						blob.Size = Vector3.new(d, d, d)
					end)
					if n < 3 then
						S.fx("pop", { c = cm, pos = to, r = r })
						S.hit(u, to, r, 3 * k, { knock = 8, slow = 1, fx = item.fx, bag = rec })
						G.after(0.05, function()
							hop(n + 1)
						end, "maionese")
					else
						S.show("label", to + UP * 6, { tx = "SPLAT!", c = cm, size = 1.3 })
						S.fx("blast", { c = cm, pos = to, r = r })
						local _, list = S.hit(u, to, r, 8 * k, { knock = 10, up = 25, stun = 1, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.5, 1, u)
							S.say(G.pos(list[i].u) + UP * 6, "SCIVOLONE!", Color3.new(1, 1, 1), 0.9)
						end
						S.fade(blob, 0.5)
						S.fade(eyes[1], 0.5)
						S.fade(eyes[2], 0.5)
					end
				end)
			end
			G.after(0.35, function()
				hop(1)
			end, "maionese")
		end,
	}
end
