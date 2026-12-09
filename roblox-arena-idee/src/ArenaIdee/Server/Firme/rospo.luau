-- ROSPO (stella F, evocazione): i due rospi giocano a CAVALLINA verso il nemico: uno salta sopra
-- l'altro ("CRA!"), poi l'altro scavalca lui, e cosi' via. All'ultimo salto il rospo atterra proprio
-- sul nemico (cerchio verde prima), gli si siede addosso e gonfia la gola come un pallone
-- ("GONF... GONF...", altro cerchio): "PLOFF!", scoppia una nube velenosa. Poi tornano rospi normali.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 170, 60)
	local THROAT = Color3.fromRGB(230, 220, 140)

	-- un salto ad arco da dove sta fino a "to"
	local function leap(o, to, time, h)
		local from = o.pos
		S.say(o.model, "CRA!", GREEN, 0.5)
		S.anim(time, function(a)
			if o.alive then
				o.pos = S.ground(from:Lerp(to, a))
				o.hover = h * 4 * a * (1 - a)
				o.facing = G.flatDir(from, to)
			end
		end, function()
			if o.alive then
				o.hover = 0
				S.fx("pop", { pos = to, r = 2, c = Color3.fromRGB(110, 170, 220) })
			end
		end)
	end

	return {
		onSpawn = function(rec)
			local units = rec.units or {}
			local A, B = units[1], units[2] or units[1]
			if not (A and A.model) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local c = G.fxColor(item.fx, GREEN)
			for i = 1, #units do
				S.hold(units[i], 3)
			end
			local tp
			S.seq({
				{ 0.3, function()
					local src = S.owner(rec) or A
					local e = S.alive(rec) and S.enemy(src, 50)
					if not (e and A.alive) then
						return
					end
					tp = S.ground(G.pos(e))
					S.show("label", A.pos + UP * 4, { tx = "CAVALLINA!", c = c })
					leap(A, A.pos:Lerp(tp, 0.35), 0.45, 4)
				end },
				{ 0.75, function()
					if tp and B.alive and S.alive(rec) then
						leap(B, B.pos:Lerp(tp, 0.65), 0.45, 5)
					end
				end },
				{ 1.05, function()
					if tp and A.alive and S.alive(rec) then
						S.warn(tp, 5, 0.7, c)
					end
				end },
				{ 1.2, function()
					if tp and A.alive and S.alive(rec) then
						leap(A, tp, 0.55, 6)
					end
				end },
				{ 1.75, function()
					if not (tp and A.alive and S.alive(rec)) then
						return
					end
					S.shake(tp, 0.6)
					S.hit(A, tp, 5, 5 * k, { knock = 10, fx = item.fx, bag = rec })
					-- la gola che si gonfia come un pallone
					S.say(A.model, "GONF... GONF...", THROAT, 0.7)
					S.warn(tp, 7, 0.7, c)
					local sac = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = THROAT, transp = 0.15, mat = "Glass", life = 1.2 })
					S.anim(0.7, function(a)
						if sac.Parent and A.alive then
							local s = 0.6 + 3.4 * a + math.sin(a * 30) * 0.2
							sac.Size = Vector3.new(s, s, s)
							sac.CFrame = CFrame.new(G.pos(A) + A.facing * (0.6 + s * 0.3))
						end
					end, function()
						S.remove(sac)
						if not (A.alive and S.alive(rec)) then
							return
						end
						S.show("label", tp + UP * 5, { tx = "PLOFF!", c = c })
						S.fx("cloud", { pos = tp, r = 7, c = c, time = 1.5 })
						S.show("smoke", tp + UP, { c = c, n = 8 })
						S.hit(A, tp, 7, 8 * k, { knock = 30, up = 8, fx = item.fx, bag = rec })
					end)
				end },
				{ 2.6, function()
					for i = 1, #units do
						S.release(units[i])
					end
				end },
			})
		end,
	}
end
