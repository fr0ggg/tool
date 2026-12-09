-- TRAMONTO (stella J, movimento): sparisci nella luce del crepuscolo e ricompari piu' in la' come sempre.
-- In piu' il sole tramonta proprio alle TUE spalle: "CHE BEL TRAMONTO...". Piu' scende, piu' la tua ombra
-- si allunga per terra fino al nemico, e chi ci sta dentro rallenta: "CHE OMBRA LUNGA...". Nell'ultimo
-- istante, quando il sole sparisce, lungo l'ombra corre il lampo verde del tramonto (la striscia si
-- illumina prima): "RAGGIO VERDE!", e il nemico viene spinto via mentre spuntano le prime stelle.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 130, 40)
	local DUSK = Color3.fromRGB(150, 80, 200)
	local SHADOW = Color3.fromRGB(35, 25, 55)
	local GREEN = Color3.fromRGB(90, 255, 140)

	local function sera(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 60)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SUN
		local violet = item.colors[2] or DUSK
		local cG = G.fxColor(item.fx, GREEN)
		local R = 3.5 * math.clamp(item.size or 1, 0.8, 1.4)
		local O = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local LEN = math.min(40, (P - O).Magnitude + 5)
		local sun = S.part({ shape = "Ball", size = Vector3.new(R * 2, R * 2, R * 2), color = cS, neon = true, life = 2.4 })
		local shade = S.part({ size = Vector3.new(2.6, 0.1, 0.1), color = SHADOW, transp = 0.25, life = 2.8 })
		local st = { len = 0.1 }
		S.say(u.model, "CHE BEL TRAMONTO...", cS, 0.9)
		S.loop(function()
			if not shade.Parent then
				return false
			end
			shade.Size = Vector3.new(2.6, 0.1, st.len)
			shade.CFrame = S.face(O + d * (st.len / 2) + UP * 0.06, d)
			return true
		end, 2.8)
		-- il sole scende dietro di te, l'ombra si allunga verso il nemico
		local top = O - d * 16 + UP * 18
		S.anim(1.8, function(a)
			if sun.Parent then
				sun.CFrame = CFrame.new(top:Lerp(O - d * 16 + UP * (R * 0.2), S.ease.inOut(a)))
			end
			st.len = 0.1 + LEN * math.min(1, a * 1.6)
		end)
		S.warn(P, 3, 0.7, violet)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "CHE OMBRA LUNGA...", violet, 0.8)
				S.line(u, O + UP, O + d * LEN + UP, 2.6, 2 * k, { knock = 0, slow = 1.8, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				if not u.alive then
					return
				end
				S.say(sun, "ULTIMO RAGGIO...", cS, 0.6)
				S.warn(P, 4, 0.6, cG)
				shade.Color = Color3.fromRGB(40, 110, 70)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.remove(sun)
				S.fx("line", { big = true, c = cG, from = O + UP * 1.5, to = O + d * LEN + UP * 1.5, w = 1.5 })
				S.flash(P + UP * 2, cG, 6)
				S.show("label", P + UP * 7, { tx = "RAGGIO VERDE!", c = cG, size = 1.4 })
				S.line(u, O + UP, O + d * LEN + UP, 3.5, 9 * k, { knock = 22, up = 6, stun = 0.4, fx = item.fx, bag = bag })
				S.show("sparkle", P + UP * 8, { c = Color3.fromRGB(255, 250, 200), c2 = violet, n = 8 })
				S.fade(shade, 0.6)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			-- il teletrasporto deve prima finire: il nemico si sceglie dopo un attimo
			G.after(0.3, function()
				sera(ps, item)
			end, "tramonto")
		end,
	}
end
