-- OSSO (stella G, lancio): lanci l'osso girando verso il nemico (cerchio d'avviso sotto di lui). Quando
-- arriva, "TOC!", dal terreno spuntano sei costole giganti che si chiudono sopra di lui come una GABBIA
-- TORACICA: "IN GABBIA!", resta rallentato. Poi l'osso fa dietrofront e torna da te passando in mezzo
-- alla gabbia, che va in pezzi ("CRAC!") e lo sbalza via. Lo riprendi al volo: "PRESO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 225, 200)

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
			local c = item.colors[1] or BONE
			local gc = G.fxColor(item.fx, c)
			local s = math.clamp(item.size or 1, 0.8, 1.6)
			local R = 3.8 * s
			local bone = S.model(item, { height = 2.2 * s })
			S.remove(bone, 4)
			S.place(bone, u.root.CFrame * CFrame.new(0.8, 1.5, -1))
			S.say(u.model, "VAI, OSSO!", c, 0.6)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and u.root and bone.Parent) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or S.aim(u, rec.ps.aim, 35))
				local fwd = G.flatDir(G.pos(u), P)
				if fwd.Magnitude < 0.5 then
					fwd = S.dir(u, rec.ps.aim)
				end
				S.warn(P, R, 0.9, gc)
				local start = S.cf(bone).Position
				S.fly(bone, start, P + UP * 3, 0.55, 3, function()
					S.fx("pop", { c = c, pos = P + UP * 3, r = 2 })
					S.say(P + UP * 5, "TOC!", c, 0.5)
				end, 4)
				-- le costole: escono da terra in cerchio e si piegano verso il centro
				local ribs = {}
				for i = 1, 6 do
					ribs[i] = S.part({ size = Vector3.new(0.7, 6 * s, 0.7), color = c, mat = "SmoothPlastic", life = 2.4 })
					ribs[i].CFrame = CFrame.new(P - UP * 5)
				end
				local rise, bend, broken = 0, 0, false
				S.loop(function(dt, t)
					for i = 1, 6 do
						local r = ribs[i]
						if r.Parent then
							local ang = i / 6 * math.pi * 2
							local foot = P + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
							local cf = CFrame.lookAt(foot, P) * CFrame.Angles(-0.15 - bend * 0.5, 0, 0)
							r.CFrame = cf * CFrame.new(0, (rise - 1) * 6 * s + 3 * s, 0)
						end
					end
					return t < 2.3 and not broken
				end, 2.4)
				S.seq({
					{ 0.55, function()
						S.anim(0.3, function(a) rise = S.ease.back(a) end)
						S.fx("uproot", { pos = P, r = R })
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a) bend = a end)
						S.show("label", P + UP * 6, { tx = "IN GABBIA!", c = gc })
						S.hit(u, P, R, 9 * k, { knock = 0, slow = 2, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 1.4, function()
						S.warn(P, R, 0.65, gc)
						S.say(bone, "E ORA...", c, 0.5)
					end },
					{ 1.6, function()
						if not (u.alive and u.root and bone.Parent) then
							return
						end
						local from = S.cf(bone).Position
						S.fly(bone, from, P + UP * 2, 0.45, 2, nil, 3)
					end },
					{ 2.05, function()
						broken = true
						for i = 1, 6 do
							local r = ribs[i]
							if r.Parent then
								S.fly(r, r.Position, S.ground(r.Position + (r.Position - P) * Vector3.new(1, 0, 1) * 1.5), 0.4, 3)
								S.fade(r, 0.45)
							end
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CRAC!", c = c })
						S.show("props", P + UP * 2, { mode = "cyl", c = c, n = 8 })
						S.hit(u, P, R, 5 * k, { knock = 28, up = 10, fx = item.fx, bag = rec })
						if u.root and bone.Parent then
							S.fly(bone, P + UP * 2, u.root.Position + UP * 1.5, 0.45, 2, function()
								S.remove(bone)
								if u.alive then
									S.say(u.model, "PRESO!", c, 0.6)
								end
							end, 3)
						end
					end },
				})
			end, "osso")
		end,
	}
end
