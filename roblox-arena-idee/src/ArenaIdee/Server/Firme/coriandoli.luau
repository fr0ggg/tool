-- CORIANDOLI (stella F, colpo): davanti a te spunta uno sparacoriandoli gigante a cono che si gira verso
-- il nemico. Sopra di lui parte il conto alla rovescia "3, 2, 1" e a terra si accende il cerchio colorato.
-- "PAM!": una nuvola di coriandoli gli esplode addosso (non sa piu' dove andare) e le stelle filanti gli
-- si avvolgono attorno come nastri di un regalo, rallentandolo. Alla fine i nastri si strappano: "TADAAA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FUCHSIA = Color3.fromRGB(255, 60, 170)
	local GOLD = Color3.fromRGB(255, 215, 60)
	local SKY = Color3.fromRGB(80, 200, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local cols = { item.colors[1] or FUCHSIA, item.colors[2] or GOLD, item.colors[3] or SKY }
			local c = G.fxColor(item.fx, cols[1])
			local R = math.max(5, (item.x and item.x.radius or 10) * 0.6) * sz
			dir = dir or S.dir(u)
			local B = S.ground(G.pos(u) + dir * 3) + UP * 1.2 * sz
			-- lo sparacoriandoli: tre anelli a strisce sempre piu' larghi (un cono)
			local cone = {}
			for i = 1, 3 do
				local w = (0.6 + 0.45 * i) * sz
				cone[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.9 * sz, w, w), color = cols[(i - 1) % 3 + 1], life = 4 })
			end
			local st = { aim = dir }
			local function draw(kick)
				local look = (st.aim + UP * 0.8).Unit
				for i = 1, 3 do
					if cone[i].Parent then
						local p = B + look * ((i - 1) * 0.85 * sz - kick)
						cone[i].CFrame = CFrame.lookAt(p, p + look) * CFrame.Angles(0, math.pi / 2, 0)
					end
				end
			end
			draw(0)
			S.say(B + UP * 3, "FESTA!", cols[2], 0.7)
			local P
			S.seq({
				{ 0.25, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 40)
					P = S.ground(e and G.pos(e) or (B + dir * 14))
					local to = G.flatDir(B, P)
					local from = st.aim
					if to.Magnitude > 0.1 then
						S.anim(0.3, function(a)
							st.aim = from:Lerp(to, a).Unit
							draw(0)
						end)
					end
					S.warn(P, R, 0.95, c)
					S.show("count", P + UP * 3, { n = 3, tx = "PAM!", c = cols[1], c2 = cols[2], dur = 0.95 })
				end },
				{ 1.2, function()
					if not (S.alive(rec) and u.alive and P) then
						return
					end
					-- il botto: rinculo del cono e nuvola di coriandoli
					S.anim(0.25, function(a)
						draw(math.sin(a * math.pi) * 0.8)
					end)
					S.show("confetti", P + UP * 4, { c = cols[1], c2 = cols[3], n = 30, r = R })
					S.show("label", P + UP * 6, { tx = "PAM!", c = cols[2], size = 1.3 })
					S.fx("pop", { c = cols[1], pos = P + UP * 2, r = R })
					local _, list = S.hit(u, P, R, 7 * k, { knock = 15, fx = item.fx, bag = rec })
					-- le stelle filanti si avvolgono attorno ai colpiti
					local wrapped = {}
					for i = 1, math.min(3, #(list or {})) do
						local t = list[i].u
						wrapped[#wrapped + 1] = t
						S.status(t, "confuse", 2, 1, u)
						S.status(t, "slow", 2, 1, u)
						S.say(t.model, "DOVE SONO?!", cols[3], 0.9)
					end
					if #wrapped == 0 then
						return
					end
					local ribbons = {}
					for i = 1, #wrapped * 3 do
						ribbons[i] = S.part({ size = Vector3.new(0.15, 0.5, 2.2), color = cols[(i - 1) % 3 + 1], neon = true, life = 2.4 })
					end
					S.loop(function(dt, t)
						if t > 2.1 then
							for i = 1, #ribbons do
								S.remove(ribbons[i])
							end
							return false
						end
						for i = 1, #ribbons do
							local v = wrapped[math.floor((i - 1) / 3) + 1]
							local r = ribbons[i]
							if v and v.alive and r.Parent then
								local tight = math.min(1, t / 0.4)
								local ang = t * 6 + (i % 3) * 2.1
								local p = G.pos(v) + UP * (((i % 3) - 1) * 1.1) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (1.4 + 4 * (1 - tight))
								r.CFrame = CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), 0.3, math.cos(ang)))
							end
						end
						return true
					end, 2.3)
					-- i nastri si strappano: piccolo colpo finale (avviso attorno a chi e' avvolto)
					local snapAt = {}
					G.after(1.4, function()
						for i = 1, #wrapped do
							if wrapped[i].alive then
								snapAt[i] = S.ground(G.pos(wrapped[i]))
								S.warn(snapAt[i], 3.5, 0.6, cols[2])
							end
						end
					end, "coriandoli")
					G.after(2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						for i = 1, #wrapped do
							local at = snapAt[i]
							if at then
								S.show("label", at + UP * 5, { tx = "TADAAA!", c = cols[2] })
								S.show("confetti", at + UP * 3, { c = cols[2], c2 = cols[1], n = 14 })
								S.hit(u, at, 3.5, 3 * k, { knock = 35, up = 15, fx = item.fx, bag = rec })
							end
						end
					end, "coriandoli")
				end },
				{ 3.6, function()
					for i = 1, 3 do
						if cone[i].Parent then
							S.fade(cone[i], 0.3)
						end
					end
				end },
			})
		end,
	}
end
