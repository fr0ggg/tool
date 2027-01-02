-- MOCHI (stella F, trappola): un mochi gigante, bianco e morbidissimo, cade davanti a te con un "PUF" e
-- tremola. Poi allunga verso il nemico una lingua di pasta elastica, piano piano (il cerchio mostra dove
-- arriva): se lo prende lo avvolge dentro una palla bianca appiccicosa ("PRESO!") e lo fa rimbalzare
-- tre volte "BOING!", sempre piu' in alto, prima di sputarlo via tutto appiccicato: "PTUI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 248, 240)
	local PINK = Color3.fromRGB(255, 180, 200)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cW = item.colors[1] or WHITE
			local cP = item.colors[2] or PINK
			dir = dir or S.dir(u)
			local M = S.ground(G.pos(u) + dir * 5)
			local D = 4 * sz
			local body = S.part({ shape = "Ball", size = Vector3.new(D, D * 0.65, D), color = cW, mat = "SmoothPlastic", life = 4 })
			local eyes, cheeks = {}, {}
			for i = 1, 2 do
				eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35) * sz, color = Color3.fromRGB(30, 30, 30), life = 4 })
				cheeks[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.3, 0.2) * sz, color = cP, life = 4 })
			end
			local st = { sq = 1, y = 14, look = dir }
			local function draw()
				local w = D * (2 - st.sq)
				local h = D * 0.65 * st.sq
				local cf = S.face(M + UP * (h / 2 + st.y), st.look)
				if body.Parent then
					body.Size = Vector3.new(w, h, w)
					body.CFrame = cf
				end
				for i = 1, 2 do
					local sx = (i - 1.5) * 1.1 * sz
					if eyes[i].Parent then
						eyes[i].CFrame = cf * CFrame.new(sx, h * 0.12, -w * 0.47)
						cheeks[i].CFrame = cf * CFrame.new(sx * 1.6, -h * 0.08, -w * 0.45)
					end
				end
			end
			draw()
			-- cade e tremola
			S.anim(0.35, function(a)
				st.y = 14 * (1 - a * a)
				draw()
			end, function()
				st.y = 0
				S.say(M + UP * 3, "PUF", cP, 0.6)
				S.fx("poof", { c = cW, pos = M, r = 3 })
				S.anim(0.5, function(a)
					st.sq = 1 - 0.35 * math.sin(a * math.pi * 3) * (1 - a)
					draw()
				end)
			end)
			local tongue = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.4 * sz, 1.4 * sz), color = cW, transp = 1, life = 4 })
			G.after(0.4, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 30)
				local P = S.ground(e and G.pos(e) or (M + dir * 12))
				local d = G.flatDir(M, P)
				if d.Magnitude > 0.1 then
					st.look = d
				end
				local r = 3.5 * sz
				S.warn(P, r, 0.75, cP)
				S.say(body, "MMMH...", cP, 0.7)
				local from = M + UP * D * 0.3
				local to = P + UP * 1.5
				tongue.Transparency = 0
				-- la lingua di pasta si allunga piano (e torna se manca)
				S.anim(0.75, function(a)
					local tip = from:Lerp(to, S.ease.inOut(a))
					local len = math.max(0.1, (tip - from).Magnitude)
					st.sq = 1 - 0.25 * a
					draw()
					if tongue.Parent then
						tongue.Size = Vector3.new(len, 1.4 * sz * (1 - 0.4 * a), 1.4 * sz * (1 - 0.4 * a))
						tongue.CFrame = CFrame.lookAt((from + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local _, list = S.hit(u, P, r, 4 * k, { knock = 0, fx = item.fx, bag = rec })
					local v = list and list[1] and list[1].u
					S.anim(0.25, function(a)
						if tongue.Parent then
							local tip = to:Lerp(from, a)
							tongue.Size = Vector3.new(math.max(0.1, (tip - from).Magnitude), 0.9 * sz, 0.9 * sz)
							tongue.CFrame = CFrame.lookAt((from + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
						end
						st.sq = 0.75 + 0.25 * a
						draw()
					end, function()
						S.remove(tongue)
					end)
					if not v then
						S.say(body, "UFFA!", cP, 0.7)
						return
					end
					-- avvolto nella palla bianca: tre rimbalzi
					S.say(v.model, "PRESO!", cP, 0.7)
					S.status(v, "stun", 2.1, 1, u)
					local ball = S.part({ shape = "Ball", size = Vector3.new(6, 6, 6) * sz, color = cW, mat = "SmoothPlastic", transp = 0.45, life = 2.6 })
					S.loop(function(dt, t)
						if not (ball.Parent and v.alive) or t > 2.3 then
							S.remove(ball)
							return false
						end
						ball.CFrame = CFrame.new(G.pos(v))
						return true
					end, 2.5)
					for n = 1, 3 do
						G.after(0.5 * (n - 1), function()
							if v.alive then
								S.warn(S.ground(G.pos(v)), 3, 0.5, cP)
							end
						end, "mochi")
						G.after(0.5 * n, function()
							if not (S.alive(rec) and u.alive and v.alive) then
								return
							end
							S.show("label", G.pos(v) + UP * 5, { tx = "BOING!", c = cP, size = 0.6 + 0.2 * n })
							S.hitOne(u, v, 3 * k, { knock = 0, up = 18 + 10 * n, fx = item.fx, bag = rec })
						end, "mochi")
					end
					G.after(1.5, function()
						if v.alive then
							S.warn(S.ground(G.pos(v)), 3.5, 0.5, cW)
						end
					end, "mochi")
					G.after(2.0, function()
						if not (S.alive(rec) and u.alive and v.alive) then
							return
						end
						S.remove(ball)
						S.show("label", G.pos(v) + UP * 5, { tx = "PTUI!", c = cW })
						S.show("props", G.pos(v) + UP * 2, { mode = "ball", c = cW, c2 = cP, n = 10, size = 0.6 })
						S.status(v, "sticky", 2, 1, u)
						S.hitOne(u, v, 2 * k, { knock = 50, fx = item.fx, bag = rec })
					end, "mochi")
				end)
			end, "mochi")
			G.after(3.5, function()
				if body.Parent then
					S.fade(body, 0.4)
					for i = 1, 2 do
						S.remove(eyes[i])
						S.remove(cheeks[i])
					end
				end
			end, "mochi")
		end,
	}
end
