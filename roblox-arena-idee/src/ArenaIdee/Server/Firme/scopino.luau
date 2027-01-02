-- SCOPINO (stella J, melee): i colpi normali restano. Al primo colpo e poi ogni quarto, accanto al nemico
-- spunta il PORTASCOPINO e lo scopino salta fuori da solo: "ORA DELLE PULIZIE!". Vola sopra la testa del
-- nemico e lo strofina a giri, "SCRUB! SCRUB!" fra bolle e lucine verdi, mentre lui fa "BLEAH!". Poi si
-- tira indietro come una mazza da golf e "SPAZZOLATA!": lo spedisce lontano tutto lucido.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 240, 245)
	local GREY = Color3.fromRGB(150, 155, 165)
	local GREEN = Color3.fromRGB(150, 230, 90)

	local function scrub(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 3.6 * sz
		local c = G.fxColor(item.fx, GREEN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local H = P + side * 4.5
		local holder = S.part({ shape = "Cylinder", size = Vector3.new(2.6, 2.2, 2.2), color = item.colors[2] or GREY,
			cf = CFrame.new(H + UP * 1.3) * CFrame.Angles(0, 0, math.pi / 2), life = 3.3 })
		local stick = S.part({ size = Vector3.new(0.4, 5 * sz, 0.4), color = item.colors[1] or WHITE, life = 3.3 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8) * sz, color = item.colors[1] or WHITE, mat = "Fabric", life = 3.3 })
		-- st.pos = punta dello scopino, st.tilt = inclinazione del manico
		local st = { pos = H + UP * 1.5, tilt = 0, swirl = false }
		S.loop(function(dt, t)
			if not head.Parent then
				return false
			end
			local p = st.pos
			if st.swirl then
				p = p + Vector3.new(math.cos(t * 14), 0, math.sin(t * 14)) * 1.6
			end
			local cf = S.face(p, d) * CFrame.Angles(st.tilt, 0, 0)
			head.CFrame = cf
			stick.CFrame = cf * CFrame.new(0, 2.5 * sz + 0.6, 0)
			return true
		end, 3.3)
		S.say(holder, "ORA DELLE PULIZIE!", WHITE, 0.9)
		S.warn(P, R, 0.9, c)
		-- salta fuori e vola sopra la testa del nemico
		local top = P + UP * 5.5
		S.anim(0.45, function(a)
			local q = (H + UP * 1.5):Lerp(top, a)
			st.pos = q + UP * math.sin(a * math.pi) * 4
		end, function()
			st.swirl = true
		end)
		local function rub(txt)
			if not u.alive then
				return
			end
			S.show("label", P + UP * 8, { tx = txt, c = WHITE, size = 1 })
			S.show("props", P + UP * 5, { mode = "ball", c = WHITE, c2 = c, n = 8, size = 0.5 })
			S.hit(u, P, R, 3 * k, { knock = 0, stun = 0.35, fx = item.fx, bag = w })
		end
		S.seq({
			{ 0.9, function()
				rub("SCRUB!")
				S.say(P + UP * 4, "BLEAH!", c, 0.6)
			end },
			{ 1.35, function()
				rub("SCRUB! SCRUB!")
				S.warn(P, R + 0.5, 0.75, c)
			end },
			-- si carica come una mazza da golf
			{ 1.5, function()
				st.swirl = false
				S.anim(0.4, function(a)
					st.pos = top:Lerp(P - d * 3 + UP * 2.2, a)
					st.tilt = -1.6 * a
				end)
			end },
			{ 2.1, function()
				S.anim(0.15, function(a)
					st.tilt = -1.6 + 3.2 * a
					st.pos = (P - d * 3 + UP * 2.2):Lerp(P + d * 2 + UP * 2.2, a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPAZZOLATA!", c = c, size = 1.3 })
				S.show("sparkle", P + d * 4 + UP * 2, { c = WHITE, n = 14 })
				S.fx("cone", { c = c, dir = d, from = P - d * 2 + UP * 2, range = 9 })
				S.hit(u, P, R + 0.5, 8 * k, { knock = 50, up = 14, fx = item.fx, bag = w })
			end },
			{ 2.6, function()
				S.fade(head, 0.4)
				S.fade(stick, 0.4)
				S.fade(holder, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			scrub(ps, item, w)
		end,
	}
end
