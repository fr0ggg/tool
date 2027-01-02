-- ARMADILLO (stella F, lancio): l'armadillo trotterella verso il nemico annusando "SNIFF SNIFF"... poi
-- si spaventa ("!") e, come fanno i veri armadilli, fa un balzo dritto in alto per lo spavento. In aria
-- si chiude a palla con le sue fasce corazzate e ricade come un sasso sul cerchio d'avviso: "BOING!".
-- Poi rimbalza via due volte (chi incrocia prende una botta) e si riapre tutto confuso: "...SCUSA".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(150, 140, 125)
	local BAND = Color3.fromRGB(205, 190, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.6)
			local c1 = item.colors[1] or SHELL
			local c2 = item.colors[2] or BAND
			local cfx = G.fxColor(item.fx, c2)
			local R = 4.5 * sz
			local f = dir or S.dir(u)
			local start = S.front(u, 3)
			local m = S.model(item, { height = 2 * sz })
			S.place(m, S.face(start, f))
			S.remove(m, 5)
			S.say(m, "SNIFF SNIFF", c2, 0.7)
			-- la palla: sfera piu' tre fasce
			local ball = S.part({ shape = "Ball", size = Vector3.new(2.6, 2.6, 2.6) * sz, color = c1, mat = "Slate", transp = 1, life = 5 })
			local bands = {}
			for i = 1, 3 do
				bands[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.75, 2.75) * sz, color = c2, mat = "Slate", transp = 1, life = 5 })
			end
			local function putBall(p, ang)
				local cf = S.face(p, f) * CFrame.Angles(ang, 0, 0)
				ball.CFrame = cf
				for i = 1, 3 do
					bands[i].CFrame = cf * CFrame.new(0, 0, (i - 2) * 0.8 * sz) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			local function curl(on)
				local t = on and 0 or 1
				ball.Transparency = t
				for i = 1, 3 do
					bands[i].Transparency = t
				end
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("BasePart") then
						d.Transparency = on and 1 or 0
					end
				end
			end
			local lock = nil
			S.seq({
				-- 1) trotterella verso il nemico (mira bloccata a 0,3 s)
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local t = S.enemy(u, 50)
					lock = t and S.ground(G.pos(t)) or S.front(u, 16)
					f = G.flatDir(start, lock)
					local stop = lock - f * math.min(6, (lock - start).Magnitude * 0.5)
					S.anim(0.5, function(a)
						if m.Parent then
							S.place(m, S.face(start:Lerp(stop, a) + UP * math.abs(math.sin(a * 18)) * 0.3, f))
						end
					end, function()
						start = stop
					end)
				end },
				-- 2) lo spavento e il balzo
				{ 0.85, function()
					if not (S.alive(rec) and lock) then
						return
					end
					S.show("label", m, { tx = "!", c = Color3.fromRGB(255, 80, 60), size = 1.4 })
					S.warn(lock, R, 1.05, cfx)
					S.fx("jump", { pos = start, c = c2 })
					local top = start + UP * 16
					S.anim(0.45, function(a)
						if m.Parent then
							S.place(m, S.face(start:Lerp(top, S.ease.out(a)), f) * CFrame.Angles(-a * 2, 0, 0))
						end
					end, function()
						curl(true)
						S.say(top, "EEK!", c2, 0.5)
						S.anim(0.6, function(a)
							putBall(top:Lerp(lock + UP * 1.3 * sz, a * a), a * 12)
						end)
					end)
				end },
				-- 3) BOING! sul cerchio
				{ 1.9, function()
					if not (S.alive(rec) and u.alive and lock) then
						return
					end
					S.show("label", lock + UP * 5, { tx = "BOING!", c = c2, size = 1.3 })
					S.fx("thud", { pos = lock, r = R })
					S.shake(lock, 1)
					S.hit(u, lock, R, 13 * k, { knock = 30, up = 35, stun = 0.5, fx = item.fx, bag = rec })
					-- due rimbalzi via, con colpetti lungo la strada
					local seen = {}
					local a0 = lock
					local hop1 = S.ground(lock + f * 7)
					local hop2 = S.ground(hop1 + f * 5)
					local last = a0
					S.anim(0.9, function(a)
						local p
						if a < 0.55 then
							local b = a / 0.55
							p = a0:Lerp(hop1, b) + UP * (1.3 * sz + 5 * 4 * b * (1 - b))
						else
							local b = (a - 0.55) / 0.45
							p = hop1:Lerp(hop2, b) + UP * (1.3 * sz + 2.5 * 4 * b * (1 - b))
						end
						putBall(p, 12 + a * 14)
						S.sweep(u, last, p, 1.5 * sz, 4 * k, { knock = 25, bag = rec }, seen)
						last = p
					end, function()
						curl(false)
						if m.Parent then
							S.place(m, S.face(hop2, f) * CFrame.Angles(0, 0, 0.3))
							S.say(m, "...SCUSA", c2, 0.9)
							S.show("glyphs", m, { tx = "?", c = c2, n = 3, mode = "orbit", dur = 1 })
							G.after(1, function()
								if m.Parent then
									S.fade(m, 0.4)
								end
							end, "armadillo")
						end
						S.fade(ball, 0.3)
						for i = 1, 3 do
							S.fade(bands[i], 0.3)
						end
					end)
				end },
			})
		end,
	}
end
