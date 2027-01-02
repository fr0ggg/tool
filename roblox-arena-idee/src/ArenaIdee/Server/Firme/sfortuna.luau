-- SFORTUNA (stella F, colpo): una nuvoletta grigia con scritto "IELLA..." si piazza sopra la testa del
-- nemico e lo segue. E la sfortuna arriva sempre in tre: prima gli cade addosso un vaso di fiori, poi un
-- secchio d'acqua, poi addirittura una lavatrice, ognuno piu' grosso e mirato dove si trovava un attimo
-- prima (ogni volta si accende il cerchio). Alla fine la nuvoletta sospira: "CHE IELLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(120, 125, 135)

	-- le tre disgrazie: ricetta, variante, colori, altezza, raggio, danno, scritta
	local FALLS = {
		{ "container", "vase", { Color3.fromRGB(170, 90, 50), Color3.fromRGB(70, 160, 60) }, 1.6, 3.2, 4, "CRASH!" },
		{ "container", "bucket", { Color3.fromRGB(80, 140, 220), Color3.fromRGB(190, 190, 200) }, 1.8, 4, 5, "SPLASH!" },
		{ "cabinet", "washer", { Color3.fromRGB(240, 240, 240), Color3.fromRGB(120, 180, 230) }, 3.4, 5.2, 8, "SBONG!" },
	}

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.5)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(110, 170, 80))
			dir = dir or S.dir(u)
			local st = { e = nil, at = S.ground(G.pos(u) + dir * 14) }
			-- la nuvoletta della iella
			local puffs = {}
			for i = 1, 3 do
				puffs[i] = S.part({ shape = "Ball", size = Vector3.new(2.2, 1.6, 2.2) * (i == 2 and 1.3 or 1), color = GREY, mat = "SmoothPlastic", transp = 0.15, life = 3.8 })
			end
			local function where()
				if st.e and st.e.alive then
					st.at = S.ground(G.pos(st.e))
				end
				return st.at
			end
			local cloud = where() + UP * 9
			S.loop(function(dt, t)
				if t > 3.5 or not S.alive(rec) then
					for i = 1, 3 do
						if puffs[i].Parent then
							S.fade(puffs[i], 0.3)
						end
					end
					return false
				end
				if t > 0.2 and not st.e then
					st.e = S.enemy(u, 45)
				end
				cloud = cloud:Lerp(where() + UP * 9, math.min(1, dt * 6))
				for i = 1, 3 do
					if puffs[i].Parent then
						puffs[i].CFrame = CFrame.new(cloud + Vector3.new((i - 2) * 1.4, math.sin(t * 3 + i) * 0.2, 0))
					end
				end
				return true
			end, 3.6)
			G.after(0.25, function()
				if puffs[2].Parent then
					S.say(puffs[2], "IELLA...", Color3.new(1, 1, 1), 1.2)
				end
			end, "sfortuna")
			for n = 1, 3 do
				local f = FALLS[n]
				G.after(0.3 + (n - 1) * 0.8, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					-- mirato dove si trova adesso: l'avviso resta li' fermo
					if not st.e then
						st.e = S.enemy(u, 45)
					end
					local P = where()
					local r = f[5] * sz
					S.warn(P, r, 0.7, c)
					local obj = S.prop(f[1], f[2], f[3], f[4] * sz)
					local top = P + UP * 18
					S.place(obj, CFrame.new(top))
					S.anim(0.7, function(a)
						if obj.Parent then
							S.place(obj, CFrame.new(top:Lerp(P, a * a)) * CFrame.Angles(a * 2, a * 3, 0))
						end
					end, function()
						if not obj.Parent then
							return
						end
						S.place(obj, CFrame.new(P) * CFrame.Angles(0, 1, 0.3))
						S.fx("thud", { pos = P, r = r })
						S.fx("poof", { c = GREY, pos = P + UP, r = r })
						S.show("label", P + UP * 5, { tx = f[7], c = c, size = 0.8 + 0.2 * n })
						S.shake(P, 0.4 * n)
						local opts = { knock = 10 + 10 * n, fx = item.fx, bag = rec }
						if n == 1 then
							opts.stun = 0.5
						elseif n == 2 then
							opts.slow = 1.5
							S.fx("geyser", { c = Color3.fromRGB(90, 170, 255), pos = P, r = r })
						else
							opts.stun = 1
							opts.up = 15
						end
						S.hit(u, P, r, f[6] * k, opts)
						S.fade(obj, 0.6)
						if n == 3 and puffs[2].Parent then
							S.say(puffs[2], "CHE IELLA!", Color3.new(1, 1, 1), 1)
						end
					end)
				end, "sfortuna")
			end
		end,
	}
end
