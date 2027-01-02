-- CORONA (stella C, potere): oltre al colpo piu' forte (il potenziamento normale) la corona scende
-- girando e ti si posa in testa. "INCHINATEVI!": un anello d'oro si allarga (avviso) e chi c'e' dentro
-- si inchina, fermo, senza poter attaccare ("INCHINO!"). Davanti a te si srotola un tappeto rosso fino
-- al nemico piu' vicino; poi la corona si stacca, vola sopra la sua testa, gira sempre piu' veloce
-- (cerchio d'avviso) e gli cade addosso: "CORONATO!". Infine torna da sola sulla tua testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)

	local function reign(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local gold = G.fxColor(item.fx, item.colors[1] or GOLD)
		local red = item.colors[2] or Color3.fromRGB(200, 30, 40)
		local time = math.clamp((item.p and item.p.time) or 8, 5, 9)
		local R = 16 * math.clamp(item.size or 1, 0.8, 1.4)

		-- la corona: dove sta (in testa o in volo) lo decide "where"
		local crown = S.model(item, { height = 1.4 })
		local where = nil -- nil = sulla testa del re
		local spin = 0
		local spinSpeed = 3
		local drop = 6 -- quanto e' sopra la testa (scende all'inizio)
		S.loop(function(dt, t)
			if not (crown.Parent and u.alive and u.root) then
				S.remove(crown)
				return false
			end
			spin = spin + dt * spinSpeed
			local p = where or (u.root.Position + UP * (2.9 + drop))
			S.place(crown, CFrame.new(p) * CFrame.Angles(0, spin, 0))
			return t < time
		end, time + 0.1)
		S.anim(0.6, function(a)
			drop = 6 * (1 - S.ease.out(a))
		end, function()
			S.show("sparkle", u, { c = gold, n = 14 })
		end)
		G.after(time, function()
			if crown.Parent then
				S.fade(crown, 0.4)
			end
		end)

		-- 1) INCHINATEVI: anello d'oro che si allarga, chi e' dentro si inchina
		S.say(u.model, "INCHINATEVI!", gold, 1.2)
		S.warn(S.ground(G.pos(u)), R, 0.9, gold)
		S.show("ring", u, { c = gold, r = R })
		local first = nil
		S.seq({
			{ 0.9, function()
				if not (u.alive and u.root) then
					return
				end
				local list = G.targets(u.team, G.pos(u), R)
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "stun", 1.8, 1, u)
					S.show("label", o, { tx = "INCHINO!", c = gold })
					S.hitOne(u, o, 4 * k, { fx = item.fx, knock = 0, bag = bag })
				end
				first = list[1] and list[1].u
				-- 2) il tappeto rosso si srotola fino a lui
				if first then
					local a0 = S.ground(G.pos(u)) + UP * 0.1
					local b0 = S.ground(G.pos(first)) + UP * 0.1
					local len = (b0 - a0).Magnitude
					local d = G.flatDir(a0, b0)
					local carpet = S.part({ size = Vector3.new(3, 0.15, 0.1), color = red, mat = "Fabric", life = 4 })
					S.anim(0.5, function(a)
						local l = math.max(0.1, len * a)
						carpet.Size = Vector3.new(3, 0.15, l)
						carpet.CFrame = S.face(a0 + d * (l / 2), d)
					end)
					G.after(3.5, function()
						S.fade(carpet, 0.4)
					end)
				end
			end },
			-- 3) la corona vola sopra il nemico e gira sempre piu' forte
			{ 1.6, function()
				if not (u.alive and first and first.alive and crown.Parent) then
					return
				end
				local over = G.pos(first) + UP * 6
				local from = S.cf(crown).Position
				local p = S.ground(G.pos(first))
				S.say(crown, "CHI E' IL RE?", gold, 1)
				S.warn(p, 4, 0.9, gold)
				S.anim(0.4, function(a)
					where = from:Lerp(over, S.ease.out(a)) + UP * (3 * math.sin(a * math.pi))
					spinSpeed = 3 + a * 15
				end, function()
					-- cade addosso
					S.anim(0.5, function(a)
						where = over:Lerp(p + UP * 2, a * a)
					end, function()
						where = p + UP * 2
						S.fx("pulse", { pos = p, r = 5, c = gold })
						S.show("label", p + UP * 4, { tx = "CORONATO!", c = gold })
						S.show("confetti", p, { c = gold, c2 = red, n = 12 })
						if u.alive then
							S.hit(u, p + UP, 4, 11 * k, { fx = item.fx, knock = 15, bag = bag })
						end
						-- 4) torna sulla testa del re
						G.after(0.5, function()
							local back = where
							S.anim(0.5, function(a)
								if u.alive and u.root then
									where = back:Lerp(u.root.Position + UP * 2.9, a) + UP * (4 * math.sin(a * math.pi))
								end
								spinSpeed = 18 - a * 15
							end, function()
								where = nil
							end)
						end)
					end)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			reign(ps, item)
		end,
	}
end
