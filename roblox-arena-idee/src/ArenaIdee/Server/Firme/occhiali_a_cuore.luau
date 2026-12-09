-- OCCHIALI A CUORE (stella Q, beam): lo sguardo che fa innamorare resta. Al primo colpo e poi ogni tre, un
-- paio di OCCHIALI A CUORE giganti vola dritto sul naso del nemico, "PLIN!": adesso vede tutto a cuoricini e
-- resta li' imbambolato coi cuoricini che gli girano attorno alla testa ("CHE CARINO!"). Intanto dal cielo
-- scende un PALLONCINO A CUORE che si gonfia sopra di lui, sempre piu' grosso (il cerchio e' l'avviso),
-- finche' "POP!": scoppia in una pioggia di coriandoli e lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 180)
	local FUCHSIA = Color3.fromRGB(230, 40, 140)
	local WHITE = Color3.fromRGB(255, 245, 250)

	-- un cuore fatto di due palle e un rombo, rivolto verso "f"
	local function heart(col, neon, life)
		return {
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = col, neon = neon, life = life }),
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = col, neon = neon, life = life }),
			S.part({ size = Vector3.new(1, 1, 0.6), color = col, neon = neon, life = life }),
		}
	end
	local function place(h, C, f, s)
		local right = Vector3.new(-f.Z, 0, f.X)
		local base = CFrame.lookAt(C, C + f)
		h[1].Size = Vector3.new(s, s, s)
		h[2].Size = Vector3.new(s, s, s)
		h[3].Size = Vector3.new(s * 0.9, s * 0.9, s * 0.6)
		h[1].CFrame = CFrame.new(C + right * s * 0.33 + UP * s * 0.2)
		h[2].CFrame = CFrame.new(C - right * s * 0.33 + UP * s * 0.2)
		h[3].CFrame = base * CFrame.new(0, -s * 0.22, 0) * CFrame.Angles(0, 0, math.pi / 4)
	end

	local function crush(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		w.heartBusy = G.now() + 2.6
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local cF = item.colors[2] or FUCHSIA
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local f = G.flatDir(P, G.pos(u))
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, 1)
		end
		local right = Vector3.new(-f.Z, 0, f.X)
		local L = 2.6
		local lensA = heart(cP, true, L)
		local lensB = heart(cP, true, L)
		local bridge = S.part({ size = Vector3.new(0.8, 0.2, 0.2), color = cF, life = L })
		local minis = {}
		for i = 1, 3 do
			minis[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cF, neon = true, transp = 1, life = L })
		end
		local balloon = heart(cF, false, L)
		local str = S.part({ size = Vector3.new(0.08, 3, 0.08), color = WHITE, life = L })
		local st = { g = 0, gs = 2, b = 0.01, by = 16, on = false }
		local G0 = G.pos(u) + UP * 3
		S.loop(function(dt, t)
			if not bridge.Parent then
				return false
			end
			local face = (e.alive and G.pos(e) or P) + UP * 1.6 + f * 1.2
			local gp = G0:Lerp(face, st.g)
			local s = st.gs
			place(lensA, gp + right * s * 0.6, f, s)
			place(lensB, gp - right * s * 0.6, f, s)
			bridge.CFrame = CFrame.lookAt(gp + UP * s * 0.2, gp + UP * s * 0.2 + f)
			for i = 1, 3 do
				local a = t * 4 + i * 2.1
				minis[i].CFrame = CFrame.new(face - f * 1.2 + UP * 2.2 + Vector3.new(math.cos(a), 0, math.sin(a)) * 1.6)
				minis[i].Transparency = st.on and 0 or 1
			end
			local bc = P + UP * (st.by + math.sin(t * 3) * 0.3)
			place(balloon, bc, f, st.b)
			str.CFrame = CFrame.new(bc - UP * (st.b * 0.6 + 1.5))
			return u.alive
		end, L)
		S.anim(0.5, function(a)
			st.g = S.ease.out(a)
			st.gs = 2 - 1.2 * a
		end)
		S.warn(P, 4, 1.6, c)
		S.anim(1.5, function(a)
			st.by = 16 - 8 * S.ease.out(a)
			st.b = 0.5 + 4 * a
		end)
		S.seq({
			{ 0.5, function()
				if not (u.alive and e.alive) then
					return
				end
				st.on = true
				S.show("label", P + UP * 6, { tx = "PLIN!", c = cP, size = 0.9 })
				S.hitOne(u, e, 2 * k, { knock = 0, fx = item.fx, bag = w })
				S.status(e, "charm", 1.2)
				S.say(P + UP * 4.5, "CHE CARINO!", WHITE, 0.9)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 9, { tx = "POP!", c = cF, size = 1.4 })
				S.show("confetti", P + UP * 8, { c = cP, c2 = cF, n = 18 })
				S.show("sparkle", P + UP * 3, { c = WHITE, n = 8 })
				S.hit(u, P, 4, 9 * k, { knock = 18, up = 10, fx = item.fx, bag = w })
				for i = 1, 3 do
					S.remove(balloon[i])
				end
				S.remove(str)
			end },
			{ 1.9, function()
				for i = 1, 3 do
					S.fade(lensA[i], 0.4)
					S.fade(lensB[i], 0.4)
					S.fade(minis[i], 0.4)
				end
				S.fade(bridge, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.heartBusy or 0) then
				return
			end
			G.after(0.1, function()
				crush(ps, item, w)
			end, "occhiali_a_cuore")
		end,
	}
end
