-- CARRO ATTREZZI (stella G, forza): "RIMOZIONE FORZATA!". Accanto al nemico spunta da terra un cartello
-- di divieto di sosta (il cerchio rosso e' l'avviso). Arriva il carro attrezzi col lampeggiante giallo,
-- il braccio della gru si allunga sopra il nemico e cala il gancio: lo aggancia, lo solleva penzolante e
-- lo trascina verso di te. Poi lo molla di colpo: "MULTA!", e un foglietto giallo gli si appiccica addosso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 200, 40)
	local RED = Color3.fromRGB(220, 40, 40)
	local STEEL = Color3.fromRGB(90, 90, 100)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local c = item.colors[1] or YEL
			local fxc = G.fxColor(item.fx, c)
			local e, at, truck, arm, cable, hook, lamp, side
			local hooked, armOut, drop = false, 0, 0
			local function ok()
				return S.alive(rec) and u.alive and e and e.alive
			end
			S.seq({
				{ 0.2, function()
					e = S.enemy(u, 60)
					if not (e and S.alive(rec)) then
						return
					end
					at = S.ground(G.pos(e))
					local d = G.flatDir(G.pos(u), at)
					side = Vector3.new(-d.Z, 0, d.X)
					-- il cartello sale da terra
					local pole = S.part({ size = Vector3.new(0.3, 5, 0.3), color = STEEL, mat = "Metal", life = 3.2 })
					local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 2.6, 2.6), color = RED, life = 3.2 })
					local bar = S.part({ size = Vector3.new(0.25, 0.4, 2.4), color = Color3.fromRGB(40, 90, 200), life = 3.2 })
					local base = at + side * 3
					S.anim(0.35, function(a)
						local y = -5 + 5 * S.ease.back(a)
						pole.CFrame = CFrame.new(base + UP * (2.5 + y))
						local top = S.face(base + UP * (5 + y), side) * CFrame.Angles(0, math.pi / 2, 0)
						disc.CFrame = top
						bar.CFrame = top * CFrame.Angles(math.rad(45), 0, 0)
					end)
					S.say(base + UP * 7, "DIVIETO DI SOSTA!", RED, 1)
					S.warn(at, 4, 1.1, RED)
					-- il carro arriva di lato e si ferma
					truck = S.model(item, { height = 6 })
					rec.truck = truck
					local park = at - side * 9
					S.anim(0.6, function(a)
						if truck.Parent then
							S.place(truck, S.face(S.ground((park - side * 25):Lerp(park, S.ease.out(a))), d))
						end
					end)
					lamp = S.part({ size = Vector3.new(1.2, 0.5, 0.6), color = Color3.fromRGB(255, 160, 0), neon = true, life = 3.6 })
					arm = S.part({ size = Vector3.new(0.6, 0.6, 1), color = c, mat = "Metal", life = 3.6 })
					cable = S.part({ size = Vector3.new(0.12, 1, 0.12), color = Color3.fromRGB(30, 30, 30), life = 3.6 })
					hook = S.part({ size = Vector3.new(0.9, 1.1, 0.4), color = STEEL, mat = "Metal", life = 3.6 })
					S.loop(function(dt, t)
						if not (S.alive(rec) and truck.Parent and arm.Parent) then
							return false
						end
						local root = S.cf(truck).Position
						local top = root + UP * 6
						lamp.CFrame = CFrame.new(top + UP * 0.4) * CFrame.Angles(0, t * 12, 0)
						lamp.Transparency = (math.floor(t * 6) % 2 == 0) and 0 or 0.7
						local over = (hooked and e and e.alive) and (G.pos(e) + UP * 5) or (at + UP * 9)
						local tip = top:Lerp(over, armOut)
						local len = math.max(1, (tip - top).Magnitude)
						arm.Size = Vector3.new(0.6, 0.6, len)
						arm.CFrame = CFrame.lookAt((top + tip) / 2, tip + Vector3.new(0, 0, 0.001))
						local hookPos = hooked and (G.pos(e) + UP * 3) or (tip - UP * (1 + drop))
						local l2 = math.max(0.3, (tip - hookPos).Magnitude)
						cable.Size = Vector3.new(0.12, l2, 0.12)
						cable.CFrame = CFrame.new((tip + hookPos) / 2)
						hook.CFrame = CFrame.new(hookPos)
						return t < 3.4
					end, 3.6)
				end },
				{ 0.8, function()
					if ok() then
						S.anim(0.3, function(a)
							armOut = S.ease.out(a)
						end)
						S.say(truck, "AGGANCIO IN CORSO...", c, 0.8)
					end
				end },
				{ 1.1, function()
					if ok() and hook.Parent then
						S.anim(0.25, function(a)
							drop = a * 4
						end)
					end
				end },
				{ 1.4, function()
					if not (ok() and at) then
						return
					end
					if (S.ground(G.pos(e)) - at).Magnitude > 5 then
						S.say(truck, "SCAPPATO!", c, 0.8)
						return
					end
					hooked = true
					S.show("label", at + UP * 6, { tx = "AGGANCIATO!", c = c })
					S.hitOne(u, e, 6 * k, { knock = 0, up = 20, fx = item.fx, bag = rec })
					S.status(e, "stun", 1.2, 1, u)
				end },
				{ 1.7, function()
					if ok() and hooked then
						G.knock(e, G.flatDir(G.pos(e), G.pos(u)) * 30 + UP * 18)
						S.warn(S.ground(G.pos(e)), 4, 0.7, fxc)
					end
				end },
				{ 2.4, function()
					if ok() and hooked then
						hooked = false
						S.show("label", G.pos(e) + UP * 4, { tx = "MULTA!", c = YEL, size = 1.3 })
						S.hit(u, S.ground(G.pos(e)), 4, 9 * k, { knock = 25, stun = 0.4, fx = item.fx, bag = rec })
						S.fx("thud", { pos = S.ground(G.pos(e)), r = 3 })
						local ticket = S.part({ size = Vector3.new(1.2, 1.6, 0.1), color = YEL, life = 1.6 })
						S.loop(function(dt, t)
							if not (ticket.Parent and e.alive) then
								return false
							end
							ticket.CFrame = CFrame.new(G.pos(e) + UP * 0.5) * CFrame.Angles(0.2, t * 2, 0.3)
							return t < 1.4
						end, 1.5)
					end
				end },
				{ 3.0, function()
					if truck and truck.Parent then
						S.say(truck, "BIP!", c, 0.5)
						local from = S.cf(truck)
						S.anim(0.6, function(a)
							if truck.Parent then
								S.place(truck, from + side * 25 * a * a)
							end
						end)
						S.fade(truck, 0.7)
					end
				end },
			})
		end,
		onEnd = function(rec)
			if rec.truck and rec.truck.Parent then
				S.remove(rec.truck)
			end
		end,
	}
end
