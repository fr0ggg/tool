-- CALMA (stella K, potere): respiri, e via fuoco, veleno e confusione come sempre. In piu' sopra la testa
-- del nemico cominciano a posarsi dei SASSI ZEN lisci, uno sopra l'altro ("TOC... TOC... TOC..."), che
-- lo seguono dovunque vada e lo rallentano: "OMMM...". Poi la torretta si mette a ondeggiare
-- ("EQUILIBRIO...?"), sotto si accende il cerchio e... "PLONK PLONK!", gli crolla tutta addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONES = { Color3.fromRGB(120, 125, 130), Color3.fromRGB(200, 200, 195), Color3.fromRGB(90, 95, 100), Color3.fromRGB(170, 165, 155) }

	local function zen(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or Color3.fromRGB(150, 210, 255)
		local c = G.fxColor(item.fx, cS)
		S.say(u.model, "RESPIRA...", cS, 0.9)
		G.after(0.25, function()
			if not u.alive then
				return
			end
			local e = S.enemy(u, 50)
			local P = S.ground(e and G.pos(e) or (G.pos(u) + S.dir(u, ps.aim) * 14))
			local stones = {}
			-- st.at = dove sta la torretta (segue il nemico finche' non e' bloccata), st.wob = ondeggio
			local st = { at = P, lock = false, wob = 0, fall = false }
			local L = 3.3
			S.loop(function(dt, t)
				if st.done then
					return false
				end
				if not st.lock and e and e.alive then
					st.at = S.ground(G.pos(e))
				end
				local base = st.at + UP * 5.2
				local h = 0
				for i = 1, #stones do
					local s = stones[i]
					if s.p.Parent and not st.fall then
						local y = s.y or 0
						local lean = math.sin(t * 5 + i * 0.7) * st.wob * i
						s.p.CFrame = CFrame.new(base + UP * (h + y) + Vector3.new(lean, 0, lean * 0.6)) * CFrame.Angles(0, i * 0.8, math.pi / 2 + lean * 0.3)
					end
					h = h + s.th
				end
				return t < L
			end, L)
			S.warn(P, 3.2, 0.7, c)
			for i = 1, 4 do
				G.after(0.25 + (i - 1) * 0.35, function()
					if not u.alive or st.fall then
						return
					end
					local w = 2.4 - i * 0.35
					local th = 0.7 - i * 0.05
					local s = { p = S.part({ shape = "Cylinder", size = Vector3.new(th, w, w), color = STONES[i], mat = "Slate", life = L }), th = th, y = 4 }
					stones[#stones + 1] = s
					S.anim(0.25, function(a)
						s.y = 4 * (1 - a * a)
					end, function()
						s.y = 0
						if not u.alive then
							return
						end
						S.say(s.p, "TOC", STONES[i], 0.4)
						if i >= 2 and e and e.alive and not st.fall then
							S.hitOne(u, e, 1.5 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
						end
					end)
				end, "calma sasso")
			end
			S.seq({
				{ 0.7, function()
					if u.alive then
						S.hit(u, P, 3.2, 2 * k, { knock = 0, slow = 1, fx = item.fx, bag = bag })
					end
					S.show("bubble", P + UP * 8, { tx = "OMMM...", c = cS })
				end },
				{ 1.6, function()
					st.lock = true
					st.wob = 0.12
					S.say(st.at + UP * 9, "EQUILIBRIO...?", cS, 0.8)
					S.warn(st.at, 4, 0.7, c)
				end },
				{ 2.3, function()
					if not u.alive then
						return
					end
					st.fall = true
					local Q = st.at
					for i = 1, #stones do
						local p = stones[i].p
						if p.Parent then
							local a = i * 1.7
							local to = S.ground(Q + Vector3.new(math.cos(a) * 3, 0, math.sin(a) * 3)) + UP * 0.4
							S.fly(p, p.Position, to, 0.3 + i * 0.05, 2, nil, 0.5)
						end
					end
					S.show("label", Q + UP * 6, { tx = "PLONK PLONK!", c = cS, size = 1.2 })
					S.shake(Q, 0.5)
					S.hit(u, Q, 4, 7 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
				end },
				{ 2.8, function()
					S.say(st.at + UP * 3, "...SERENITA'.", cS, 0.8)
					for i = 1, #stones do
						if stones[i].p.Parent then
							S.fade(stones[i].p, 0.4)
						end
					end
				end },
				{ 3.25, function()
					st.done = true
				end },
			})
		end, "calma")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			zen(ps, item)
		end,
	}
end
