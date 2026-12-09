-- PUGNO A RAZZO (stella J, shoot): il pugno che parte e torna resta. Al primo colpo e poi ogni tre un
-- secondo pugno gigante atterra davanti al nemico, nocche in su, e fa il CONTO ALLA ROVESCIA con le dita:
-- si apre un dito alla volta, "3!", "2!", "1!" (il cerchio a terra e' l'avviso). Poi si richiude di
-- scatto e "DECOLLO!": parte verso il cielo come un razzo con un montante che spedisce in alto il nemico.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(175, 180, 190)
	local RED = Color3.fromRGB(215, 45, 40)
	local FLAME = Color3.fromRGB(255, 160, 40)

	local function countdown(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local c1 = item.colors[1] or STEEL
		local c2 = item.colors[2] or RED
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local F = P - d * 2
		local life = 3.4
		local palm = S.part({ size = Vector3.new(2.6, 2.2, 2.4), color = c1, mat = "Metal", life = life })
		local cuff = S.part({ shape = "Cylinder", size = Vector3.new(1.2, 3, 3), color = c2, mat = "Metal", life = life })
		local thumb = S.part({ size = Vector3.new(0.7, 1.4, 0.7), color = c1, mat = "Metal", life = life })
		local fingers = {}
		for i = 1, 4 do
			fingers[i] = S.part({ size = Vector3.new(0.55, 1.6, 0.55), color = c1, mat = "Metal", life = life })
		end
		local fire = S.part({ shape = "Ball", size = Vector3.new(2, 3, 2), color = FLAME, neon = true, transp = 1, life = life })
		local st = { y = 22, ang = { 90, 90, 90, 90 } }
		S.loop(function()
			if not palm.Parent then
				return false
			end
			local base = CFrame.lookAt(F + UP * st.y, F + UP * st.y + d)
			cuff.CFrame = base * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0, math.pi / 2)
			palm.CFrame = base * CFrame.new(0, 2.3, 0)
			thumb.CFrame = base * CFrame.new(1.6, 2.6, -0.4)
			fire.CFrame = base * CFrame.new(0, -1, 0)
			for i = 1, 4 do
				local hinge = base * CFrame.new(-0.95 + (i - 1) * 0.63, 3.4, -0.9)
				fingers[i].CFrame = hinge * CFrame.Angles(math.rad(st.ang[i]), 0, 0) * CFrame.new(0, 0.8, 0)
			end
			return true
		end, life)
		-- atterra davanti al nemico, nocche in su
		S.anim(0.4, function(a)
			st.y = 22 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = F, r = 3 })
			S.shake(F, 0.4)
		end)
		S.warn(P - d, 4.5, 1.5, c)
		S.say(u.model, "CONTO ALLA ROVESCIA!", c, 0.8)
		local words = { "3!", "2!", "1!" }
		local function open(i)
			if not (u.alive and palm.Parent) then
				return
			end
			local from = st.ang[i]
			S.anim(0.2, function(a)
				st.ang[i] = from * (1 - S.ease.back(a))
			end)
			S.show("label", F + UP * 7, { tx = words[i], c = c, size = 0.9 + i * 0.2 })
		end
		S.seq({
			{ 0.6, function() open(1) end },
			{ 1.0, function() open(2) end },
			{ 1.4, function() open(3) end },
			{ 1.7, function()
				-- si richiude di scatto
				for i = 1, 4 do
					st.ang[i] = 95
				end
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				fire.Transparency = 0.2
				S.show("label", F + UP * 8, { tx = "DECOLLO!", c = FLAME, size = 1.3 })
				S.show("smoke", F, { c = Color3.fromRGB(200, 200, 200), n = 8 })
				S.hit(u, P - d, 4.5, 12 * k, { up = 30, knock = 6, fx = item.fx, bag = w })
				S.anim(0.9, function(a)
					st.y = a * a * 45
				end, function()
					S.show("firework", F + UP * 45, { c = c, c2 = FLAME, n = 10 })
					for _, p in ipairs({ palm, cuff, thumb, fire, fingers[1], fingers[2], fingers[3], fingers[4] }) do
						S.remove(p)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.rovT or -10) < 3 then
				return
			end
			w.rovT = G.now()
			countdown(ps, item, w)
		end,
	}
end
