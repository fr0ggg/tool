-- OVETTO CON SORPRESA (stella M, bomb): l'ovetto di plastica a due colori vola davanti al nemico e traballa,
-- "COSA C'E' DENTRO?". "POP!": il guscio di sopra salta via e ne esce il giocattolino: un pulcino a carica
-- con la chiavetta che gira sulla schiena. Marcia rigido dritto contro il nemico e ci sbatte, "TOC!", torna
-- indietro e ci risbatte, "TOC!" (il cerchio avvisa ogni volta). Poi la chiavetta impazzisce, "TRRRRR...",
-- e la sorpresa vera arriva: "BOOM!", un botto di coriandoli che confonde chi c'e' attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHICK = Color3.fromRGB(255, 220, 50)
	local BEAK = Color3.fromRGB(255, 140, 30)
	local KEY = Color3.fromRGB(190, 195, 205)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cTop = item.colors[1] or Color3.fromRGB(250, 250, 250)
			local cBot = item.colors[2] or Color3.fromRGB(255, 150, 40)
			local c = G.fxColor(item.fx, cBot)
			local L = 3.4
			local bot = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.4, 2.4) * sz, color = cBot, life = L })
			local top = S.part({ shape = "Ball", size = Vector3.new(2.3, 2.3, 2.3) * sz, color = cTop, life = L })
			local body = S.part({ shape = "Ball", size = Vector3.new(1.5, 1.5, 1.5) * sz, color = CHICK, life = L })
			local beak = S.part({ shape = "Wedge", size = Vector3.new(0.3, 0.4, 0.5) * sz, color = BEAK, life = L })
			local key = S.part({ size = Vector3.new(0.15, 0.9, 0.5) * sz, color = KEY, mat = "Metal", life = L })
			local st = { egg = G.pos(u) + UP * 3, chick = nil, wob = 0, key = 0, keySpd = 6, lid = 0, look = dir }
			S.loop(function(dt, t)
				if not body.Parent then
					return false
				end
				local ecf = CFrame.new(st.egg) * CFrame.Angles(0, 0, math.sin(t * 25) * 0.25 * st.wob)
				bot.CFrame = ecf
				if st.lid == 0 then
					top.CFrame = ecf * CFrame.new(0, 0.9 * sz, 0)
				end
				st.key = st.key + st.keySpd * (dt or 0.03)
				local cp = st.chick or (st.egg - UP * 3)
				local ccf = CFrame.lookAt(cp, cp + st.look) * CFrame.Angles(0, math.sin(t * 18) * 0.3, 0)
				body.CFrame = ccf
				beak.CFrame = ccf * CFrame.new(0, 0.1, -0.85 * sz) * CFrame.Angles(math.pi / 2, 0, 0)
				key.CFrame = ccf * CFrame.new(0, 0.2, 0.9 * sz) * CFrame.Angles(0, 0, st.key)
				return true
			end, L)
			G.after(0.15, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				st.look = d
				local Q = P - d * 5 + UP * 1.2 * sz
				local from = st.egg
				S.anim(0.45, function(a)
					st.egg = from:Lerp(Q, a) + UP * 6 * math.sin(a * math.pi)
				end, function()
					S.fx("thud", { pos = Q, r = 1.5 })
					st.wob = 1
					S.say(bot, "COSA C'E' DENTRO?", cBot, 0.7)
				end)
				local function bump(at, hitAt, dmg, n)
					S.warn(P, 3, hitAt - at + 0.05, c)
					S.anim(hitAt - at, function(a)
						st.chick = (Q - d * 0.3):Lerp(P - d * 1.2 + UP * 0.8 * sz, a) + UP * 0.25 * math.abs(math.sin(a * 18))
					end, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 4, { tx = "TOC!", c = CHICK, size = 0.8 + 0.2 * n })
						S.hit(u, P, 3, dmg * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
					end)
				end
				S.seq({
					{ 0.65, function()
						st.wob = 0
						st.lid = 1
						S.show("label", Q + UP * 3, { tx = "POP!", c = cTop, size = 0.9 })
						S.fly(top, top.Position, Q + UP * 3 - d * 3, 0.5, 4, function()
							S.fade(top, 0.3)
						end, 3)
						st.chick = Q + UP * 0.6
						S.say(body, "PIO PIO!", CHICK, 0.5)
					end },
					{ 0.85, function()
						bump(0, 0.55, 3, 1)
					end },
					{ 1.45, function()
						S.anim(0.2, function(a)
							st.chick = (P - d * 1.2):Lerp(Q - d * 0.3, a) + UP * 0.8 * sz
						end, function()
							bump(0, 0.55, 3, 2)
						end)
					end },
					{ 2.2, function()
						st.keySpd = 40
						S.say(body, "TRRRRR...", KEY, 0.7)
						S.warn(P, 6 * sz, 0.6, c)
					end },
					{ 2.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "BOOM!", c = cBot, size = 1.5 })
						S.show("confetti", P + UP * 3, { c = CHICK, c2 = cBot, n = 16 })
						S.fx("boom", { c = c, pos = P, r = 6 * sz })
						local _, list = S.hit(u, P, 6 * sz, 9 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.6)
						end
						S.fade(body, 0.2)
						S.fade(beak, 0.2)
						S.fade(key, 0.2)
						S.fade(bot, 0.3)
					end },
				})
			end, "ovetto")
		end,
	}
end
